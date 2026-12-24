-- ============================================================
-- PASAR GELAP migrasi v1.0.6 — jalankan SEKALI di SQL Editor
-- project pasar-gelap yang sudah berjalan (aman diulang,
-- tanpa drop data). Sesudah ini aplikasi v1.0.6 bisa:
--   * setting diskon/label original/gratis ongkir/garansi
--     per produk dari Pengaturan Admin,
--   * rating dari tabel reviews, terjual dari order asli.
-- ============================================================

-- 1) Kolom setting produk baru.
alter table public.products
    add column if not exists discount_percent integer not null default 0,
    add column if not exists is_original boolean not null default false,
    add column if not exists original_label text not null default 'Original 100%',
    add column if not exists free_shipping boolean not null default false,
    add column if not exists warranty_days integer not null default 0;

-- 2) Tabel ulasan pembeli.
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
alter table public.reviews enable row level security;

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

-- 3) Terjual asli: agregat qty order_items dari order berstatus
-- Dikirim/Selesai. Security definer agar publik membaca total
-- per produk tanpa melihat order orang lain.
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

-- 4) Bersihkan angka contoh seed lama (produk TIDAK dihapus).
-- Aplikasi v1.0.6 memang sudah mengabaikan kolom ini, ini hanya
-- supaya data di dashboard ikut jujur.
update public.products
set rating = 0, sold = 0
where id like 'demo-%';

-- 5) Setting awal produk contoh: label original + garansi 7 hari
-- untuk semua, gratis ongkir untuk sneakers + kaos, persen
-- diskon dihitung dari harga coret yang sudah ada.
update public.products
set is_original = true, warranty_days = 7
where id like 'demo-%';
update public.products
set free_shipping = true
where id in ('demo-sepatu-sneakers', 'demo-kaos');
update public.products
set discount_percent = ((compare_price - price) * 100 / compare_price)
where compare_price > price and discount_percent = 0;

-- 6) Segarkan cache skema API.
notify pgrst, 'reload schema';

-- 7) Realtime Google Sheet: store_settings + trigger pg_net.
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

notify pgrst, 'reload schema';
