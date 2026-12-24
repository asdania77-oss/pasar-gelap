-- ============================================================
-- PASAR GELAP — skema database Supabase
-- Aplikasi jualan online native Android (full Rust) oleh Duha / DWDA.
--
-- Cara pakai:
--   1. Buat project di https://supabase.com (gratis).
--   2. Buka SQL Editor -> New query -> tempel seluruh file ini -> Run.
--   3. Di aplikasi: Akun -> Pengaturan Supabase -> isi Project URL
--      (Settings -> API -> Project URL) dan anon/publishable key
--      (Settings -> API -> anon public). JANGAN pernah memakai
--      service_role key di aplikasi.
--   4. Daftar akun di aplikasi, lalu jadikan admin dengan query
--      di bagian paling bawah file ini.
-- ============================================================

create extension if not exists pgcrypto;

-- ---------- Tabel ----------
create table if not exists public.categories (
    id         uuid primary key default gen_random_uuid(),
    name       text not null unique,
    created_at timestamptz not null default now()
);

create table if not exists public.products (
    -- id teks supaya produk demo (demo-...) dan produk admin
    -- (produk-<timestamp>) dari aplikasi bisa langsung dipakai.
    id            text primary key,
    name          text not null,
    category_id   uuid references public.categories(id) on delete set null,
    category_name text not null default 'Elektronik',
    price         bigint not null default 0 check (price >= 0),
    compare_price bigint not null default 0 check (compare_price >= 0),
    stock         integer not null default 0 check (stock >= 0),
    -- rating/sold lama hanya cache; tampilan aplikasi memakai
    -- agregat reviews + RPC product_sales, bukan kolom ini.
    rating        double precision not null default 0,
    sold          integer not null default 0,
    discount_percent integer not null default 0
                  check (discount_percent between 0 and 95),
    is_original   boolean not null default false,
    original_label text not null default 'Original 100%',
    free_shipping boolean not null default false,
    warranty_days integer not null default 0 check (warranty_days >= 0),
    description   text not null default '',
    image_url     text not null default '',
    variants      jsonb not null default '[]'::jsonb,
    is_active     boolean not null default true,
    created_at    timestamptz not null default now(),
    updated_at    timestamptz not null default now()
);

-- Kolom v1.0.6 untuk project yang tabel products-nya sudah ada
-- (aman dijalankan berulang, tanpa drop data).
alter table public.products
    add column if not exists discount_percent integer not null default 0,
    add column if not exists is_original boolean not null default false,
    add column if not exists original_label text not null default 'Original 100%',
    add column if not exists free_shipping boolean not null default false,
    add column if not exists warranty_days integer not null default 0;

create table if not exists public.profiles (
    id         uuid primary key references auth.users(id) on delete cascade,
    email      text not null default '',
    role       text not null default 'customer' check (role in ('customer', 'admin')),
    created_at timestamptz not null default now()
);

create table if not exists public.orders (
    id              uuid primary key default gen_random_uuid(),
    code            text not null,
    user_id         uuid not null references auth.users(id) on delete cascade,
    subtotal        bigint not null default 0,
    shipping        bigint not null default 0,
    total           bigint not null default 0,
    -- Siap untuk Midtrans via Edge Function nanti; MVP manual:
    -- cod / transfer / qris, payment_status: pending / paid / failed.
    payment_method  text not null default 'cod',
    payment_status  text not null default 'pending',
    status          text not null default 'Menunggu Pembayaran'
                    check (status in ('Menunggu Pembayaran', 'Diproses',
                                      'Dikirim', 'Selesai', 'Dibatalkan')),
    recipient_name  text not null default '',
    recipient_phone text not null default '',
    address         text not null default '',
    created_at      timestamptz not null default now(),
    updated_at      timestamptz not null default now()
);

create table if not exists public.order_items (
    id         uuid primary key default gen_random_uuid(),
    order_id   uuid not null references public.orders(id) on delete cascade,
    -- Tanpa FK keras: snapshot nama/harga tetap valid walau produk
    -- dihapus, dan produk demo lokal tetap bisa dipesan.
    product_id text not null default '',
    name       text not null default '',
    variant    text not null default '',
    price      bigint not null default 0,
    qty        integer not null default 1 check (qty > 0)
);

create table if not exists public.reviews (
    id         uuid primary key default gen_random_uuid(),
    product_id text not null references public.products(id) on delete cascade,
    user_id    uuid not null references auth.users(id) on delete cascade,
    rating     integer not null check (rating between 1 and 5),
    comment    text not null default '',
    created_at timestamptz not null default now()
);

create index if not exists idx_reviews_product
    on public.reviews (product_id, created_at desc);
create index if not exists idx_products_active_category
    on public.products (is_active, category_name);
create index if not exists idx_products_created
    on public.products (created_at);
create index if not exists idx_orders_user
    on public.orders (user_id, created_at desc);
create index if not exists idx_orders_status
    on public.orders (status, created_at desc);
create index if not exists idx_order_items_order
    on public.order_items (order_id);

-- ---------- Helper: apakah user login adalah admin? ----------
create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
    select exists (
        select 1 from public.profiles
        where id = auth.uid() and role = 'admin'
    );
$$;

-- ---------- Terjual asli per produk ----------
-- Definisi terjual: jumlah qty order_items dari order berstatus
-- Dikirim atau Selesai. Security definer supaya publik bisa
-- membaca total per produk tanpa bisa melihat order orang lain
-- (RLS orders/order_items tetap tertutup).
create or replace function public.product_sales()
returns table (product_id text, sold bigint)
language sql
stable
security definer
set search_path = public
as $$
    select oi.product_id, coalesce(sum(oi.qty), 0)::bigint as sold
    from public.order_items oi
    join public.orders o on o.id = oi.order_id
    where o.status in ('Dikirim', 'Selesai')
    group by oi.product_id;
$$;
grant execute on function public.product_sales() to anon, authenticated;

-- ---------- Trigger: profile otomatis untuk user Auth baru ----------
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
    insert into public.profiles (id, email, role)
    values (new.id, coalesce(new.email, ''), 'customer')
    on conflict (id) do nothing;

    return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
    after insert on auth.users
    for each row execute function public.handle_new_user();

-- ---------- Trigger: category_id mengikuti category_name ----------
create or replace function public.products_fill_category()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
    insert into public.categories (name) values (new.category_name)
    on conflict (name) do nothing;
    select id into new.category_id
    from public.categories where name = new.category_name;
    new.updated_at = now();
    return new;
end;
$$;

drop trigger if exists trg_products_fill_category on public.products;
create trigger trg_products_fill_category
    before insert or update on public.products
    for each row execute function public.products_fill_category();

-- ---------- Row Level Security ----------
alter table public.categories  enable row level security;
alter table public.products    enable row level security;
alter table public.profiles    enable row level security;
alter table public.orders      enable row level security;
alter table public.order_items enable row level security;
alter table public.reviews     enable row level security;

-- Kategori: publik boleh baca, admin kelola.
drop policy if exists "kategori baca publik" on public.categories;
create policy "kategori baca publik" on public.categories
    for select using (true);
drop policy if exists "kategori admin kelola" on public.categories;
create policy "kategori admin kelola" on public.categories
    for all using (public.is_admin()) with check (public.is_admin());

-- Produk: publik baca yang aktif, admin baca semua + kelola.
drop policy if exists "produk aktif baca publik" on public.products;
create policy "produk aktif baca publik" on public.products
    for select using (is_active or public.is_admin());
drop policy if exists "produk admin tambah" on public.products;
create policy "produk admin tambah" on public.products
    for insert with check (public.is_admin());
drop policy if exists "produk admin ubah" on public.products;
create policy "produk admin ubah" on public.products
    for update using (public.is_admin()) with check (public.is_admin());
drop policy if exists "produk admin hapus" on public.products;
create policy "produk admin hapus" on public.products
    for delete using (public.is_admin());

-- Profil: user baca profil sendiri, admin baca/kelola semua.
-- User TIDAK bisa menaikkan role sendiri (tidak ada policy update
-- untuk customer); perubahan role hanya oleh admin / SQL Editor.
drop policy if exists "profil baca sendiri atau admin" on public.profiles;
create policy "profil baca sendiri atau admin" on public.profiles
    for select using (id = auth.uid() or public.is_admin());
drop policy if exists "profil admin kelola" on public.profiles;
create policy "profil admin kelola" on public.profiles
    for update using (public.is_admin()) with check (public.is_admin());

-- Order: customer hanya order miliknya, admin lihat + ubah semua.
drop policy if exists "order baca milik sendiri atau admin" on public.orders;
create policy "order baca milik sendiri atau admin" on public.orders
    for select using (user_id = auth.uid() or public.is_admin());
drop policy if exists "order buat milik sendiri" on public.orders;
create policy "order buat milik sendiri" on public.orders
    for insert with check (user_id = auth.uid());
drop policy if exists "order admin ubah" on public.orders;
create policy "order admin ubah" on public.orders
    for update using (public.is_admin()) with check (public.is_admin());

-- Item order: mengikuti kepemilikan order induknya.
drop policy if exists "item baca milik sendiri atau admin" on public.order_items;
create policy "item baca milik sendiri atau admin" on public.order_items
    for select using (
        public.is_admin()
        or exists (select 1 from public.orders o
                   where o.id = order_id and o.user_id = auth.uid())
    );
drop policy if exists "item buat untuk order sendiri" on public.order_items;
create policy "item buat untuk order sendiri" on public.order_items
    for insert with check (
        exists (select 1 from public.orders o
                where o.id = order_id and o.user_id = auth.uid())
    );

-- Ulasan: publik boleh baca (rating tampil untuk semua), user
-- login hanya menulis ulasan untuk dirinya, admin kelola semua.
drop policy if exists "ulasan baca publik" on public.reviews;
create policy "ulasan baca publik" on public.reviews
    for select using (true);
drop policy if exists "ulasan tulis milik sendiri" on public.reviews;
create policy "ulasan tulis milik sendiri" on public.reviews
    for insert with check (user_id = auth.uid());
drop policy if exists "ulasan ubah milik sendiri atau admin" on public.reviews;
create policy "ulasan ubah milik sendiri atau admin" on public.reviews
    for update using (user_id = auth.uid() or public.is_admin())
    with check (user_id = auth.uid() or public.is_admin());
drop policy if exists "ulasan hapus milik sendiri atau admin" on public.reviews;
create policy "ulasan hapus milik sendiri atau admin" on public.reviews
    for delete using (user_id = auth.uid() or public.is_admin());

-- ---------- Storage: foto produk ----------
insert into storage.buckets (id, name, public)
values ('product-images', 'product-images', true)
on conflict (id) do nothing;

drop policy if exists "foto produk baca publik" on storage.objects;
create policy "foto produk baca publik" on storage.objects
    for select using (bucket_id = 'product-images');
drop policy if exists "foto produk admin unggah" on storage.objects;
create policy "foto produk admin unggah" on storage.objects
    for insert with check (bucket_id = 'product-images' and public.is_admin());
drop policy if exists "foto produk admin ubah" on storage.objects;
create policy "foto produk admin ubah" on storage.objects
    for update using (bucket_id = 'product-images' and public.is_admin())
    with check (bucket_id = 'product-images' and public.is_admin());
drop policy if exists "foto produk admin hapus" on storage.objects;
create policy "foto produk admin hapus" on storage.objects
    for delete using (bucket_id = 'product-images' and public.is_admin());

-- ---------- Realtime Google Sheet (v1.0.6) ----------
-- store_settings: key-value khusus admin (sakelar realtime +
-- URL Apps Script). RLS: hanya admin yang bisa baca/tulis, user
-- biasa tidak melihat URL-nya.
create table if not exists public.store_settings (
    key        text primary key,
    value      text not null default '',
    updated_at timestamptz not null default now()
);
alter table public.store_settings enable row level security;
drop policy if exists "setting toko admin saja" on public.store_settings;
create policy "setting toko admin saja" on public.store_settings
    for all using (public.is_admin()) with check (public.is_admin());

-- Trigger kejadian ke Apps Script memakai pg_net. Bila sakelar
-- realtime_google_sheet = 'true' dan apps_script_url terisi,
-- setiap INSERT/UPDATE/DELETE products/orders/order_items/reviews
-- mengirim POST JSON ringkas {event, table, record_id,
-- changed_at}. Apps Script mencatatnya di tab Log Realtime;
-- isi tab data lengkap diperbarui aplikasi PASAR GELAP lewat
-- export lengkap otomatis (pemantauan 30 detik saat aplikasi
-- terbuka), karena trigger tidak membawa seluruh data toko.
create extension if not exists pg_net with schema extensions;

create or replace function public.notify_sheet_event()
returns trigger
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
    enabled text;
    script_url text;
    record_id text;
begin
    select value into enabled from public.store_settings
        where key = 'realtime_google_sheet';
    if enabled is distinct from 'true' then
        return coalesce(new, old);
    end if;
    select value into script_url from public.store_settings
        where key = 'apps_script_url';
    if script_url is null or script_url = '' then
        return coalesce(new, old);
    end if;
    record_id := coalesce(
        (to_jsonb(new) ->> 'id'),
        (to_jsonb(old) ->> 'id'), '');
    perform net.http_post(
        url := script_url,
        body := jsonb_build_object(
            'event', tg_op,
            'table', tg_table_name,
            'record_id', record_id,
            'changed_at', now()),
        headers := '{"Content-Type": "application/json"}'::jsonb,
        timeout_milliseconds := 5000
    );
    return coalesce(new, old);
exception when others then
    -- Gagal kirim kejadian tidak boleh menggagalkan transaksi toko.
    return coalesce(new, old);
end;
$$;

drop trigger if exists trg_sheet_event_products on public.products;
create trigger trg_sheet_event_products
    after insert or update or delete on public.products
    for each row execute function public.notify_sheet_event();
drop trigger if exists trg_sheet_event_orders on public.orders;
create trigger trg_sheet_event_orders
    after insert or update or delete on public.orders
    for each row execute function public.notify_sheet_event();
drop trigger if exists trg_sheet_event_order_items on public.order_items;
create trigger trg_sheet_event_order_items
    after insert or update or delete on public.order_items
    for each row execute function public.notify_sheet_event();
drop trigger if exists trg_sheet_event_reviews on public.reviews;
create trigger trg_sheet_event_reviews
    after insert or update or delete on public.reviews
    for each row execute function public.notify_sheet_event();

-- ---------- Seed kategori + produk contoh ----------
insert into public.categories (name) values
    ('Sepatu'), ('Tas'), ('Jam'), ('Elektronik'), ('Pakaian')
on conflict (name) do nothing;

insert into public.products
    (id, name, category_name, price, compare_price, stock, rating, sold,
     description, image_url, variants, is_active,
     discount_percent, is_original, original_label, free_shipping,
     warranty_days)
values
    ('demo-sepatu-running', 'Sepatu Running Air Max Premium', 'Sepatu',
     749000, 1069000, 24, 0, 0,
     'Sepatu running ringan dengan sole empuk, breathable mesh, dan desain premium untuk aktivitas harian maupun olahraga.',
     '', '["39","40","41","42","43","44"]'::jsonb, true, 0, true, 'Original 100%', false, 7),
    ('demo-sepatu-sneakers', 'Sepatu Sneakers Putih', 'Sepatu',
     349000, 499000, 40, 0, 0,
     'Sneakers putih bersih, sol karet anti licin, cocok untuk gaya kasual setiap hari.',
     '', '["39","40","41","42","43"]'::jsonb, true, 0, true, 'Original 100%', false, 7),
    ('demo-tas-kulit', 'Tas Kulit Pria Premium', 'Tas',
     429000, 0, 18, 0, 0,
     'Tas selempang kulit premium warna hitam, banyak kantong, tali adjustable, anti air ringan.',
     '', '["Hitam","Cokelat"]'::jsonb, true, 0, true, 'Original 100%', false, 7),
    ('demo-jam-chrono', 'Jam Tangan Chrono Hitam', 'Jam',
     899000, 1299000, 12, 0, 0,
     'Jam tangan chrono strap kulit, kaca anti gores, tahan percikan air, garansi 7 hari.',
     '', '["Strap Kulit","Strap Stainless"]'::jsonb, true, 0, true, 'Original 100%', false, 7),
    ('demo-headphone', 'Headphone Bluetooth Pro', 'Elektronik',
     599000, 899000, 35, 0, 0,
     'Headphone bluetooth bass mantap, baterai sampai 40 jam, mic jernih untuk telepon dan live.',
     '', '["Hitam","Putih"]'::jsonb, true, 0, true, 'Original 100%', false, 7),
    ('demo-smartwatch', 'Smartwatch Series 9', 'Elektronik',
     1299000, 1799000, 20, 0, 0,
     'Smartwatch layar AMOLED, notifikasi HP, pantau detak jantung dan langkah, baterai awet.',
     '', '["Hitam","Silver"]'::jsonb, true, 0, true, 'Original 100%', false, 7),
    ('demo-kamera', 'Kamera Mirrorless 24MP', 'Elektronik',
     4799000, 0, 6, 0, 0,
     'Kamera mirrorless 24MP untuk foto dan video konten, autofocus cepat, layar sentuh flip.',
     '', '["Body Only","Kit 15-45mm"]'::jsonb, true, 0, true, 'Original 100%', false, 7),
    ('demo-hoodie', 'Hoodie Oversize Premium', 'Pakaian',
     249000, 399000, 50, 0, 0,
     'Hoodie fleece tebal lembut, potongan oversize, sablon dada premium, tidak mudah melar.',
     '', '["M","L","XL","XXL"]'::jsonb, true, 0, true, 'Original 100%', false, 7),
    ('demo-kaos', 'Kaos Polos Cotton Combed', 'Pakaian',
     89000, 149000, 120, 0, 0,
     'Kaos cotton combed 30s adem menyerap keringat, jahitan rapi, banyak pilihan warna.',
     '', '["M","L","XL"]'::jsonb, true, 0, true, 'Original 100%', false, 7),
    ('demo-tas-ransel', 'Tas Ransel Anti Maling', 'Tas',
     319000, 459000, 27, 0, 0,
     'Ransel anti maling dengan kantong laptop 15 inci, port USB, bahan anti air.',
     '', '["Hitam","Abu"]'::jsonb, true, 0, true, 'Original 100%', false, 7)
on conflict (id) do nothing;

-- Contoh setting gratis ongkir per produk + persen diskon seed
-- dihitung dari harga coret supaya badge konsisten.
update public.products
set free_shipping = true
where id in ('demo-sepatu-sneakers', 'demo-kaos');
update public.products
set discount_percent = ((compare_price - price) * 100 / compare_price)
where compare_price > price and discount_percent = 0;

-- ============================================================
-- JADIKAN AKUNMU ADMIN (jalankan setelah daftar di aplikasi):
--   update public.profiles set role = 'admin'
--   where email = 'emailmu@contoh.id';
-- ============================================================
