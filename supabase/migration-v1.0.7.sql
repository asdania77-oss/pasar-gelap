-- ============================================================
-- PASAR GELAP migrasi v1.0.7 — jalankan SEKALI di SQL Editor
-- project pasar-gelap yang sudah berjalan (aman diulang,
-- tanpa drop data). Sesudah ini aplikasi v1.0.7 bisa:
--   * admin kelola metode pembayaran (COD/QRIS/Transfer),
--   * admin kelola metode jasa kirim + ongkirnya,
--   * admin kelola banyak rekening bank sekaligus,
--   * admin upload gambar QRIS statik (URL di payment_settings),
--   * ongkir dibayar dulu via QRIS/transfer termasuk pesanan COD,
--   * pesanan mencatat jasa kirim + bayar sekarang/nanti,
--   * harga modal/HPP per produk + snapshot modal per item
--     pesanan untuk export penjualan/laba owner (tanpa data
--     pembeli).
-- ============================================================

-- 1) Metode pembayaran (sakelar aktif/nonaktif dikelola admin).
create table if not exists public.payment_methods (
    code        text primary key,
    name        text not null,
    description text not null default '',
    is_active   boolean not null default true,
    sort_order  integer not null default 0,
    updated_at  timestamptz not null default now()
);

-- 2) Metode jasa kirim + ongkir (dikelola admin).
create table if not exists public.shipping_methods (
    id         text primary key,
    name       text not null,
    cost       bigint not null default 0 check (cost >= 0),
    eta_days   integer not null default 0 check (eta_days >= 0),
    note       text not null default '',
    is_active  boolean not null default true,
    sort_order integer not null default 0,
    updated_at timestamptz not null default now()
);

-- 3) Rekening bank toko (bisa banyak sekaligus, dikelola admin).
create table if not exists public.bank_accounts (
    id             text primary key,
    bank_name      text not null,
    account_number text not null,
    account_holder text not null default '',
    is_active      boolean not null default true,
    sort_order     integer not null default 0,
    updated_at     timestamptz not null default now()
);

-- 4) Pengaturan pembayaran publik (URL gambar QRIS statik).
-- Berbeda dari store_settings (khusus admin): tabel ini dibaca
-- publik supaya customer melihat QRIS, ditulis hanya admin.
create table if not exists public.payment_settings (
    key        text primary key,
    value      text not null default '',
    updated_at timestamptz not null default now()
);

-- 5) Kolom pesanan: jasa kirim + rincian bayar sekarang/nanti.
-- payment_status: pending | shipping_paid (ongkir COD lunas) |
-- paid (lunas) | failed.
alter table public.orders
    add column if not exists shipping_method text not null default '',
    add column if not exists pay_now bigint not null default 0,
    add column if not exists pay_later bigint not null default 0;

-- 5b) Harga modal/HPP khusus admin (lihat blok tabel modal
-- sesudah seed di bawah): tidak ada kolom modal di products
-- maupun order_items yang bisa dibaca customer.

-- 6) RLS: baca publik (customer melihat pilihan aktif di checkout;
-- admin melihat semua termasuk nonaktif untuk dikelola),
-- tulis hanya admin.
alter table public.payment_methods  enable row level security;
alter table public.shipping_methods enable row level security;
alter table public.bank_accounts    enable row level security;
alter table public.payment_settings enable row level security;

drop policy if exists "metode pembayaran baca publik" on public.payment_methods;
create policy "metode pembayaran baca publik" on public.payment_methods
    for select using (true);
drop policy if exists "metode pembayaran admin kelola" on public.payment_methods;
create policy "metode pembayaran admin kelola" on public.payment_methods
    for all using (public.is_admin()) with check (public.is_admin());

drop policy if exists "jasa kirim baca publik" on public.shipping_methods;
create policy "jasa kirim baca publik" on public.shipping_methods
    for select using (true);
drop policy if exists "jasa kirim admin kelola" on public.shipping_methods;
create policy "jasa kirim admin kelola" on public.shipping_methods
    for all using (public.is_admin()) with check (public.is_admin());

drop policy if exists "rekening bank baca publik" on public.bank_accounts;
create policy "rekening bank baca publik" on public.bank_accounts
    for select using (true);
drop policy if exists "rekening bank admin kelola" on public.bank_accounts;
create policy "rekening bank admin kelola" on public.bank_accounts
    for all using (public.is_admin()) with check (public.is_admin());

drop policy if exists "pengaturan pembayaran baca publik" on public.payment_settings;
create policy "pengaturan pembayaran baca publik" on public.payment_settings
    for select using (true);
drop policy if exists "pengaturan pembayaran admin kelola" on public.payment_settings;
create policy "pengaturan pembayaran admin kelola" on public.payment_settings
    for all using (public.is_admin()) with check (public.is_admin());

-- 7) Seed awal wajar (tidak menimpa setting admin yang sudah ada).
insert into public.payment_methods (code, name, description, is_active, sort_order)
values
    ('COD', 'COD',
     'Produk dibayar saat barang sampai; ongkir dibayar dulu via QRIS/transfer',
     true, 1),
    ('QRIS', 'QRIS',
     'Scan QRIS statik toko, bayar total sekarang', true, 2),
    ('Transfer Bank', 'Transfer Bank',
     'Transfer ke rekening toko, bayar total sekarang', true, 3)
on conflict (code) do nothing;

insert into public.shipping_methods (id, name, cost, eta_days, note, is_active, sort_order)
values
    ('reguler', 'Reguler', 15000, 3, '', true, 1),
    ('ekspres', 'Ekspres', 25000, 1, '', true, 2),
    ('antar-sendiri', 'Antar Sendiri', 10000, 1,
     'Diantar langsung oleh toko', true, 3)
on conflict (id) do nothing;

-- Rekening bank TIDAK di-seed: admin mengisi rekening aslinya
-- sendiri dari Pengaturan Admin (tidak ada nomor contoh palsu).
insert into public.payment_settings (key, value)
values ('qris_image_url', '')
on conflict (key) do nothing;

-- 8) Tabel modal khusus admin + snapshot transaksi.

-- Harga modal/HPP KHUSUS ADMIN (keamanan v1.0.7): modal per
-- biji TIDAK disimpan di products yang baca publik. Tabel ini
-- hanya bisa dibaca/ditulis admin (RLS public.is_admin());
-- anon/customer tidak bisa membaca sama sekali lewat REST.
create table if not exists public.product_costs (
    product_id text primary key
        references public.products(id) on delete cascade,
    cost_price bigint not null default 0 check (cost_price >= 0),
    updated_at timestamptz not null default now()
);
-- Snapshot modal transaksi juga khusus admin: pembeli pemilik
-- order tidak boleh membaca modal dari order_items.
create table if not exists public.order_item_costs (
    order_item_id uuid primary key
        references public.order_items(id) on delete cascade,
    cost_price bigint not null default 0 check (cost_price >= 0),
    created_at timestamptz not null default now()
);
alter table public.product_costs enable row level security;
alter table public.order_item_costs enable row level security;
revoke all on public.product_costs from anon;
revoke all on public.order_item_costs from anon;
grant select, insert, update, delete
    on public.product_costs, public.order_item_costs to authenticated;

drop policy if exists "modal produk admin saja" on public.product_costs;
create policy "modal produk admin saja" on public.product_costs
    for select using (public.is_admin());
drop policy if exists "modal produk admin tambah" on public.product_costs;
create policy "modal produk admin tambah" on public.product_costs
    for insert with check (public.is_admin());
drop policy if exists "modal produk admin ubah" on public.product_costs;
create policy "modal produk admin ubah" on public.product_costs
    for update using (public.is_admin()) with check (public.is_admin());
drop policy if exists "modal produk admin hapus" on public.product_costs;
create policy "modal produk admin hapus" on public.product_costs
    for delete using (public.is_admin());

drop policy if exists "snapshot modal admin saja" on public.order_item_costs;
create policy "snapshot modal admin saja" on public.order_item_costs
    for select using (public.is_admin());
drop policy if exists "snapshot modal admin tambah" on public.order_item_costs;
create policy "snapshot modal admin tambah" on public.order_item_costs
    for insert with check (public.is_admin());
drop policy if exists "snapshot modal admin ubah" on public.order_item_costs;
create policy "snapshot modal admin ubah" on public.order_item_costs
    for update using (public.is_admin()) with check (public.is_admin());
drop policy if exists "snapshot modal admin hapus" on public.order_item_costs;
create policy "snapshot modal admin hapus" on public.order_item_costs
    for delete using (public.is_admin());

-- Pindahkan modal lama bila kolom publik sempat ada, lalu hapus
-- kolomnya. Migrasi v1.0.7 belum live, jadi normalnya tidak ada
-- data yang dipindahkan; blok ini menjaga data bila sudah terisi.
do $$
begin
    if exists (select 1 from information_schema.columns
               where table_schema = 'public' and table_name = 'products'
                 and column_name = 'cost_price') then
        execute $sql$
            insert into public.product_costs (product_id, cost_price)
            select id, cost_price from public.products
            where cost_price > 0
            on conflict (product_id) do update
                set cost_price = excluded.cost_price, updated_at = now()
        $sql$;
    end if;
    if exists (select 1 from information_schema.columns
               where table_schema = 'public' and table_name = 'order_items'
                 and column_name = 'cost_price') then
        execute $sql$
            insert into public.order_item_costs (order_item_id, cost_price)
            select id, cost_price from public.order_items
            where cost_price > 0
            on conflict (order_item_id) do nothing
        $sql$;
    end if;
end;
$$;
alter table public.products drop column if exists cost_price;
alter table public.order_items drop column if exists cost_price;

-- Snapshot modal otomatis saat item pesanan dibuat. Security
-- definer supaya checkout customer tetap jalan tanpa akses ke
-- product_costs; nilai kiriman client diabaikan karena client
-- tidak mengirim modal sama sekali.
create or replace function public.snapshot_order_item_cost()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
    insert into public.order_item_costs (order_item_id, cost_price)
    values (
        new.id,
        coalesce((select pc.cost_price from public.product_costs pc
                  where pc.product_id = new.product_id), 0)
    )
    on conflict (order_item_id) do nothing;
    return new;
end;
$$;
drop trigger if exists trg_snapshot_order_item_cost on public.order_items;
create trigger trg_snapshot_order_item_cost
    after insert on public.order_items
    for each row execute function public.snapshot_order_item_cost();

-- 9) Segarkan cache skema API.
notify pgrst, 'reload schema';
