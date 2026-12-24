# PASAR GELAP — Aplikasi Jualan Online Android

Aplikasi toko online **native Android full Rust** (UI + logika bisnis Rust asli,
bukan WebView/PWA) dengan backend **Supabase**. Tema gelap premium hitam
aksen hijau-oranye, tombol oval membulat, mobile-first.

**Pembuat: Duha / DWDA** — Lombok Timur, Indonesia.

## Download

Unduh APK terbaru dari halaman
[Releases](https://github.com/asdania77-oss/pasar-gelap/releases/latest),
lalu install di HP Android (izinkan "install dari sumber tidak dikenal"
bila diminta). Aplikasi mengecek update sendiri sesudah beranda stabil (15 detik)
dan menawarkan download + install versi baru di dalam aplikasi.

## Fitur

- **Beranda** — pencarian, banner diskon, kategori (Sepatu, Tas, Jam,
  Elektronik, Pakaian), grid Produk Pilihan dengan rating, terjual,
  harga coret, tombol Beli, dan tombol refresh ↻ di header.
- **Refresh halaman** — semua halaman utama (Beranda, Detail Produk,
  Keranjang, Pesanan, Akun, Pengaturan Admin, Pesanan Masuk) bisa
  **ditarik ke bawah untuk refresh** saat posisi scroll paling atas:
  indikator "Tarik untuk refresh" → "Lepaskan untuk refresh" →
  spinner "Memperbarui…". Refresh berhasil indikatornya hilang
  diam-diam tanpa tulisan/toast sukses; bila gagal pesan tampil
  jelas diawali kata "Error:" + penyebab singkat, membungkus
  maksimal 3 baris di dalam layar. Pesanan Saya/Pesanan Masuk
  tersinkron dari Supabase (user: miliknya, admin: semua). Refresh memuat ulang data lokal terbaru,
  menghitung ulang keranjang terhadap harga/stok terbaru (item yang
  produknya hilang dibersihkan), dan bila Supabase terkonfigurasi
  menyinkronkan katalog dari server. Bila jaringan gagal, pesan
  error singkat tampil dan data lama tetap dipakai.
- **Scroll responsif & mulus** — konten mengikuti jari 1:1 sejak
  gerakan kecil, lemparan jari lanjut meluncur (fling) lalu berhenti
  halus, frame mengikuti vsync layar tanpa jeda buatan, teks digambar
  ter-batch, dan kartu di luar layar tidak digambar. Saat diam,
  aplikasi tidak menggambar ulang layar yang sama (hemat baterai).
- **Detail produk** — gambar besar, diskon, rating/terjual/stok,
  pilihan varian/ukuran, jumlah, deskripsi, Tambah ke Keranjang,
  Beli Sekarang.
- **Keranjang & checkout** — ubah jumlah, hapus item, nama/HP/alamat
  penerima, pilihan **jasa kirim** (ongkir mengikuti metode
  terpilih; gratis ongkir produk/belanja ≥ Rp500.000 tetap
  berlaku), pilihan pembayaran aktif **COD / QRIS / Transfer
  Bank**, nomor pesanan otomatis. **Ongkir dibayar dulu** via
  QRIS statik toko / transfer bank, termasuk pesanan COD: harga
  produk COD dibayar saat barang sampai, ongkirnya dibayar
  sekarang. Rincian "Bayar ongkir dulu sekarang" dan "Bayar saat
  barang sampai" tampil jelas; gambar QRIS bisa diketuk untuk
  perbesar dan **semua rekening bank aktif tampil sekaligus**
  (ketuk untuk salin nomor), meski COD yang dipilih.
- **Pesanan** — daftar order dengan status Menunggu Pembayaran,
  Diproses, Dikirim, Selesai, Dibatalkan.
- **Akun** — mode tamu (belanja langsung tanpa login), login/daftar
  Supabase, Pengaturan Supabase, Cek Update.
- **Pengaturan Admin** — menu khusus yang **hanya muncul untuk akun
  login dengan role admin** dari Supabase `profiles`; tamu dan user
  biasa tidak melihat menu admin sama sekali, dan logout
  menghilangkannya seketika. Isinya: tambah/edit/hapus produk (nama,
  kategori, harga, harga coret, **modal per biji khusus admin**,
  stok, deskripsi, varian), kelola metode pembayaran, jasa kirim,
  rekening bank, upload QRIS statik, lihat pesanan masuk + ubah
  status + tandai ongkir/total dibayar, ringkasan
  produk/pesanan/omzet.
- **Upload gambar dari galeri** — di form Tambah/Edit Produk ada
  tombol **Pilih Gambar dari Galeri** (pemilih gambar sistem
  Android, tanpa izin storage). Gambar diproses di HP (orientasi
  EXIF dihormati, sisi terpanjang maks 1280px, JPEG kualitas 82),
  pratinjaunya tampil di form, lalu saat **Simpan Produk** gambar
  diupload ke bucket Storage `product-images` memakai sesi admin,
  URL publiknya menjadi foto produk, produk tersimpan ke Supabase,
  dan katalog langsung disinkronkan. Kolom URL foto manual tetap
  ada sebagai alternatif.
- **Diskon & label per produk** — admin mengatur persen diskon
  (atau harga coret; yang lain dihitung otomatis), label Original
  (teks bisa diganti), gratis ongkir per produk, dan garansi
  berapa hari. Badge `-X%`, harga coret, dan label tampil
  konsisten di Beranda/Detail hanya bila settingnya aktif.
  Produk gratis ongkir tidak menambah ongkir; keranjang campuran
  dikenai ongkir flat sekali untuk produk yang tidak gratis,
  dan belanja ≥ Rp500.000 tetap gratis ongkir semuanya.
- **Rating & terjual asli** — bintang adalah rata-rata ulasan
  pembeli (tabel `reviews`), terjual dihitung dari pesanan
  berstatus Dikirim/Selesai di Supabase. Belum ada ulasan tampil
  "Belum ada ulasan", belum ada penjualan tampil Terjual 0 —
  bukan angka contoh. User login bisa memberi bintang + ulasan
  di Detail Produk.
- **Pembayaran & pengiriman (admin)** — di Pengaturan Admin ada
  bagian **Pembayaran & Pengiriman**: sakelar aktif/nonaktif
  COD/QRIS/Transfer Bank, **Upload QRIS** statik dari galeri
  (pratinjau tampil, gambar tampil besar di checkout), kelola
  **jasa kirim** (tambah/edit/hapus/nonaktif: nama, ongkir Rp,
  estimasi hari, keterangan), dan kelola **rekening bank**
  (tambah/edit/hapus/nonaktif: bank, nomor, atas nama; bisa
  banyak sekaligus). Semua tersimpan di Supabase dan sinkron ke
  checkout customer.
- **Export penjualan & laba owner (admin)** — di Pengaturan Admin
  ada bagian **Export Data** dengan format data penjualan untuk
  melihat laba owner, **tanpa data pembeli** (nama/HP/alamat/
  email tidak ikut): **Export CSV Penjualan & Laba** (satu file
  CSV bertanda bagian Penjualan/Ringkasan Laba/Laba per
  Produk/Promo & Diskon/Ongkir)
  dan **Kirim Sekarang ke Google Sheet** lewat Google Apps
  Script web app milik admin. Hanya pesanan Dikirim/Selesai yang
  masuk penjualan. Laba dihitung dari **modal per biji** yang
  diisi admin di form produk dan disimpan di tabel khusus
  admin `product_costs` (bukan kolom `products` publik, jadi
  customer/anon tidak bisa membaca modal lewat REST; snapshot
  modal tercatat trigger server di `order_item_costs` khusus
  admin); produk modal 0 ditandai "Modal belum diisi — laba
  belum akurat". Di Google Sheet tampilannya berwarna rapi
  profesional (judul laporan, header hijau, kartu angka utama,
  baris TOTAL berumus, untung hijau/rugi merah); CSV tidak bisa
  berwarna, strukturnya tetap rapi. Ini data laba toko, simpan
  baik-baik.
- **Realtime Google Sheet (admin)** — sakelar di Export Data:
  saat menyala dan aplikasi terbuka, perubahan data Supabase
  dipantau ringan tiap 30 detik dan export penjualan/laba
  dikirim otomatis ke Google Sheet (dengan debounce anti-spam,
  status Terhubung/Terputus + waktu kirim terakhir). Di server,
  trigger database (pg_net) juga mengirim kejadian ringkas ke
  Apps Script yang dicatat di tab Log Realtime. Batasnya: isi
  tab penjualan/laba diperbarui aplikasi, jadi bila aplikasi
  tertutup lama, pembaruan lengkap menunggu aplikasi dibuka
  lagi (kejadian tetap tercatat di log).
- **Mode demo lokal** — tanpa login pun aplikasi langsung bisa
  dipakai belanja: produk contoh, keranjang, checkout, dan pesanan
  tersimpan di HP dan bertahan setelah aplikasi ditutup.
- **Auto-update** — cek rilis GitHub terbaru sesudah beranda stabil
  15 detik (hanya sekali per pembukaan) lewat redirect halaman
  rilis, tanpa bergantung API GitHub yang bisa kena batas 403;
  versi baru diunduh dan diinstall dari dalam aplikasi. Kegagalan
  cek update tidak menampilkan kode error mentah dan tidak
  mengganggu belanja.
- **Tempel & salin clipboard** — semua kolom input (Project URL,
  publishable key, login/daftar, pencarian, checkout, form admin)
  bisa ditempel dari clipboard: ketuk kolom lalu tombol
  **Tempel** di keyboard, atau **tekan lama** kolomnya. Tombol
  **Salin** menyalin isi kolom aktif. Tempelan dirapikan otomatis
  (spasi/baris baru URL & key dibuang).
- **Diagnostik crash** — tahap startup terakhir + catatan panic
  disimpan di HP; bila sesi sebelumnya berhenti sebelum beranda
  stabil, pembukaan berikutnya menampilkan dialog Catatan Error
  Terakhir (tahap + pesan) dengan tombol Salin Log, Hapus Log,
  dan Lanjut / Coba Lagi.

## Menyambungkan Supabase

Project Supabase toko ini **sudah terisi sebagai bawaan aplikasi**
(Project URL + publishable key publik dengan Row Level Security),
jadi tidak wajib menempel apa pun: buka **Akun → Pengaturan
Supabase** → **Tes Koneksi** → **Sinkronkan Produk**. Kolom tetap
bisa diganti ke project sendiri lewat tombol **Tempel** / tekan
lama kolom, lalu **Simpan Pengaturan**; pengaturan yang disimpan
sendiri tidak ditimpa bawaan. **Jangan pernah** memakai
`service_role` key di aplikasi.

Mau memakai project Supabase sendiri? Tanpa rebuild:

1. Buat project gratis di [supabase.com](https://supabase.com).
2. Buka **SQL Editor → New query**, tempel seluruh isi
   [`supabase/schema.sql`](supabase/schema.sql), lalu **Run**.
   Skema membuat tabel `categories`, `products`, `orders`,
   `order_items`, `profiles`, `reviews`, `store_settings`,
   `payment_methods`, `shipping_methods`, `bank_accounts`,
   `payment_settings`, Row Level Security yang aman (publik
   hanya membaca produk aktif + pilihan pembayaran/jasa
   kirim/bank/QRIS, customer hanya order miliknya, admin
   mengelola produk/order/pengaturan), bucket Storage
   `product-images` (baca publik, tulis admin), dan seed 10
   produk contoh + metode pembayaran/jasa kirim awal.
   Project yang sudah berjalan cukup menjalankan
   `supabase/migration-v1.0.7.sql` sekali (idempoten).
3. Di Supabase buka **Settings → API**: salin **Project URL** dan
   **anon public key** (publishable key). **Jangan pernah** memakai
   `service_role` key di aplikasi.
4. Di aplikasi: **Akun → Pengaturan Supabase** → tempel Project URL
   + anon/publishable key (tombol **Tempel** di keyboard atau tekan
   lama kolomnya) → **Simpan Pengaturan** → **Tes Koneksi** →
   **Sinkronkan Produk**. Katalog, login, dan order mulai memakai
   Supabase; bila jaringan gagal, aplikasi menampilkan pesan jelas
   dan tetap memakai data lokal.

### Menjadikan akunmu admin

Daftar akun dulu di aplikasi (Akun → Daftar), lalu di SQL Editor
Supabase jalankan:

```sql
update public.profiles set role = 'admin'
where email = 'emailmu@contoh.id';
```

Login ulang di aplikasi; menu **Pengaturan Admin** muncul khusus
untuk akun itu (user biasa/tamu tidak melihatnya) dan perubahan
produk/status order terkirim ke Supabase. Foto produk dipilih
langsung dari galeri HP di form produk dan terupload otomatis ke
bucket `product-images` saat produk disimpan.

## Export penjualan & laba ke Google Sheet (admin)

Formatnya data penjualan untuk melihat laba owner, **bukan data
pembeli**: nama, nomor HP, alamat, dan email pembeli tidak ikut
terexport. Sebelum export, isi **Modal per Biji (Rp)** tiap
produk di form Tambah/Edit Produk supaya laba akurat. Modal
disimpan di tabel `product_costs` khusus admin (RLS hanya admin),
bukan di tabel `products` baca publik, dan katalog customer tidak
pernah memintanya. Modal itu per biji: untung per
biji = harga jual satuan − modal per biji, total keuntungan =
untung per biji × qty terjual, dan total modal stok = modal per
biji × stok saat ini (mis. modal Rp50.000/biji, stok 1000 →
total modal stok Rp50.000.000). Form admin menampilkan
pratinjau untung per biji + total modal stok saat modal/harga/
stok diisi. Snapshot modal tercatat otomatis oleh trigger server ke tabel
`order_item_costs` khusus admin saat item pesanan dibuat (checkout
customer tidak mengirim modal), jadi laba historis tidak berubah
saat modal diubah dan pembeli tidak bisa membaca snapshot itu. Produk yang
modalnya masih 0 ditandai di export "Modal belum diisi — laba
belum akurat".

Tab/bagiannya:

- **Penjualan** — satu baris per item terjual dari pesanan
  Dikirim/Selesai: tanggal, kode pesanan, status, produk,
  varian, qty, harga jual satuan, subtotal jual, tag **PROMO**
  untuk item yang terjual dengan harga diskon, diskon %,
  potongan per biji, total potongan, ongkir dibayar pembeli,
  metode pembayaran, jasa kirim, modal per biji, total modal,
  untung per biji, total keuntungan, margin %, keterangan
  modal. Kolom ongkir per pesanan tetap ada untuk ditelusur,
  tetapi total ongkir resmi diambil dari tab Ongkir agar tidak
  dobel hitung per item.
- **Ringkasan Laba** — per hari + total keseluruhan: jumlah
  pesanan, item terjual, omzet produk, ongkir terkumpul, total
  modal, **laba penjualan normal**, **laba promo**, **kerugian
  promo** (harga diskon di bawah modal, tampil negatif merah),
  laba kotor akhir sesudah semuanya, margin %, rata-rata laba
  per pesanan, kolom **Biaya Lain** kosong untuk diisi owner,
  dan **Laba Bersih = Laba Kotor − Biaya Lain** dengan rumus
  sheet. Isian Biaya Lain dipertahankan per tanggal pada
  export berikutnya. Kartu angka utama juga menampilkan
  Kerugian Promo dan Total Ongkir.
- **Laba per Produk** — produk, harga jual satuan, modal per
  biji, untung per biji, qty terjual, omzet, total modal
  terjual, total keuntungan, margin %, stok tersisa, total
  modal stok, keterangan modal.
- **Promo & Diskon** — semua produk aktif yang sedang diskon:
  harga normal/coret, diskon %, potongan per biji, harga
  sesudah diskon per biji, modal per biji, selisih harga diskon
  vs modal per biji, status **UNTUNG** (harga diskon di atas
  modal) / **RUGI** (di bawah modal, kerugian mengurangi laba
  keseluruhan) / **IMPAS** (sama dengan modal), stok, qty
  terjual selama promo, total keuntungan/kerugian promo, dan
  label Original/gratis ongkir/garansi bila aktif. Contoh:
  normal Rp100.000 diskon 30% → Rp70.000, modal Rp50.000 →
  untung Rp20.000/biji; diskon 60% → Rp40.000 → rugi
  Rp10.000/biji.
- **Ongkir** — per pesanan berhasil (Dikirim/Selesai): tanggal,
  kode pesanan, jasa kirim, metode pembayaran, ongkir dibayar
  pembeli, tag **ONGKIR LUNAS** / **ONGKIR BELUM LUNAS** /
  **GRATIS ONGKIR**, dan keterangan COD bayar dulu via
  QRIS/bank bila relevan. Di bawahnya total ongkir keseluruhan,
  total lunas, total belum lunas, jumlah pesanan gratis
  ongkir, dan rata-rata ongkir per pesanan (rumus sheet).
  Pesanan dibatalkan/menunggu tidak ikut.

Di Google Sheet, Apps Script memformat laporan jadi sangat rapi
dan profesional **dengan warna**: judul laporan hijau tua di
baris atas tiap tab + tanggal export, kartu angka utama
(Omzet, Total Modal Terjual, Laba Kotor, Laba Bersih, Margin)
di tab Ringkasan Laba, header kolom hijau teks putih tebal rata
tengah + freeze + filter, baris data banding selang-seling
dengan garis tipis, format Rupiah `Rp #,##0` dan persen margin,
baris TOTAL oranye dengan rumus SUM asli sheet, keuntungan
positif hijau dan rugi merah, lebar kolom disesuaikan isi,
warna tab berbeda (Penjualan hijau, Ringkasan Laba oranye, Laba
per Produk hijau tua, Promo & Diskon ungu, Ongkir biru, Log
Realtime abu), tag PROMO/UNTUNG/RUGI/ONGKIR LUNAS berwarna latar
berbeda, dan print landscape
fit-to-width bila didukung. CSV tidak bisa berwarna; format
warna berlaku untuk Google Sheet lewat Apps Script, CSV tetap
rapi strukturnya.

Jalur tanpa setup: **Pengaturan Admin → Export Data → Export CSV
Penjualan & Laba**, simpan file-nya (mis. ke Google Drive), lalu
di Google Sheets pilih File → Import. CSV-nya satu file
bertanda bagian Penjualan, Ringkasan Laba, Laba per Produk,
Promo & Diskon, dan Ongkir.

Jalur langsung + realtime memakai Google Apps Script milikmu
sendiri (tidak ada kredensial Google di aplikasi):

1. Di aplikasi: **Pengaturan Admin → Export Data → Salin Kode
   Apps Script**.
2. Buka [script.google.com](https://script.google.com) → New
   project, hapus isi `Code.gs`, tempel kode tadi.
3. **Deploy → New deployment → Web app**: Execute as **Me**,
   Who has access **Anyone**. Salin URL web app (berakhiran
   `/exec`).
4. Di aplikasi tempel URL itu di kolom **URL Google Apps
   Script** → **Simpan URL** → **Kirim Sekarang ke Google
   Sheet**. Spreadsheet "PASAR GELAP Export" dibuat otomatis di
   Drive akunmu dengan tab Penjualan, Ringkasan Laba, Laba per
   Produk, Promo & Diskon, Ongkir; export berikutnya mengganti
   isi lama (Biaya Lain
   isianmu dipertahankan) dan tab lama format data pembeli
   dihapus otomatis.
5. Nyalakan sakelar **Realtime Google Sheet** untuk kirim
   otomatis saat data berubah selama aplikasi terbuka. Sakelar
   dan URL tercatat di tabel `store_settings` Supabase (hanya
   admin yang bisa membaca/menulisnya lewat RLS) dan trigger
   database mengirim kejadian ke tab Log Realtime.

<details>
<summary>Kode Apps Script (sama dengan tombol Salin di aplikasi)</summary>

```javascript
// PASAR GELAP — penerima export penjualan & laba owner.
// Cara pakai:
// 1. Buka script.google.com -> New project, hapus isi Code.gs,
//    tempel seluruh kode ini.
// 2. Deploy -> New deployment -> Web app.
//    Execute as: Me. Who has access: Anyone.
// 3. Salin URL Web app (berakhiran /exec), tempel di aplikasi
//    PASAR GELAP: Akun -> Pengaturan Admin -> Export Data ->
//    URL Google Apps Script -> Simpan.
// 4. Ketuk "Kirim Sekarang ke Google Sheet" di aplikasi. Sheet
//    dibuat otomatis di Google Drive akunmu dengan tab berwarna
//    rapi: Penjualan, Ringkasan Laba (kartu angka utama di atas),
//    Laba per Produk, Promo & Diskon, Ongkir, Log Realtime.
//    Tanpa data pembeli. Export
//    berikutnya mengganti isi lama; kolom Biaya Lain yang kamu
//    isi per tanggal di Ringkasan Laba dipertahankan.
var SPREADSHEET_NAME = 'PASAR GELAP Export';
var PENJUALAN_HEADERS = ['Tanggal', 'Kode Pesanan', 'Status', 'Produk',
  'Varian', 'Qty', 'Harga Jual Satuan', 'Subtotal Jual', 'Tag',
  'Diskon %', 'Potongan per Biji', 'Total Potongan',
  'Ongkir Dibayar Pembeli', 'Metode Pembayaran', 'Jasa Kirim',
  'Modal per Biji', 'Total Modal', 'Untung per Biji',
  'Total Keuntungan', 'Margin %', 'Keterangan Modal'];
var RINGKASAN_HEADERS = ['Tanggal', 'Jumlah Pesanan', 'Item Terjual',
  'Omzet Produk', 'Ongkir Terkumpul', 'Total Modal',
  'Laba Penjualan Normal', 'Laba Promo', 'Kerugian Promo',
  'Laba Kotor', 'Margin %', 'Rata-rata Laba per Pesanan',
  'Biaya Lain', 'Laba Bersih'];
var PROMO_HEADERS = ['Produk', 'Harga Normal/Coret', 'Diskon %',
  'Potongan per Biji', 'Harga Sesudah Diskon per Biji',
  'Modal per Biji', 'Selisih Harga Diskon vs Modal per Biji',
  'Status', 'Stok', 'Qty Terjual Selama Promo',
  'Total Keuntungan/Kerugian Promo', 'Label'];
var ONGKIR_HEADERS = ['Tanggal', 'Kode Pesanan', 'Jasa Kirim',
  'Metode Pembayaran', 'Ongkir Dibayar Pembeli', 'Tag', 'Keterangan'];
var LABA_PRODUK_HEADERS = ['Produk', 'Harga Jual Satuan',
  'Modal per Biji', 'Untung per Biji', 'Qty Terjual', 'Omzet',
  'Total Modal Terjual', 'Total Keuntungan', 'Margin %',
  'Stok Tersisa', 'Total Modal Stok', 'Keterangan Modal'];
// Tema warna toko: hijau tua/hitam elegan + aksen oranye.
var WARNA = {
  judul: '#0B2E1F', subjudul: '#14532D', header: '#15803D',
  banding: '#EAF5EE', putih: '#FFFFFF', total: '#F97316',
  totalTeks: '#FFFFFF', garis: '#D5E3D8', teks: '#1F2937',
  positif: '#15803D', negatif: '#DC2626', kartu: '#ECFDF5'
};
var KOLOM_UANG = ['Harga Jual Satuan', 'Subtotal Jual',
  'Potongan per Biji', 'Total Potongan',
  'Ongkir Dibayar Pembeli', 'Modal per Biji', 'Total Modal',
  'Untung per Biji', 'Total Keuntungan', 'Omzet Produk',
  'Ongkir Terkumpul', 'Laba Penjualan Normal', 'Laba Promo',
  'Kerugian Promo', 'Laba Kotor', 'Rata-rata Laba per Pesanan',
  'Biaya Lain', 'Laba Bersih', 'Omzet', 'Total Modal Terjual',
  'Total Modal Stok', 'Harga Normal/Coret',
  'Harga Sesudah Diskon per Biji',
  'Selisih Harga Diskon vs Modal per Biji',
  'Total Keuntungan/Kerugian Promo'];
var KOLOM_UNTUNG = ['Untung per Biji', 'Total Keuntungan',
  'Laba Penjualan Normal', 'Laba Promo', 'Kerugian Promo',
  'Laba Kotor', 'Laba Bersih', 'Margin %',
  'Selisih Harga Diskon vs Modal per Biji',
  'Total Keuntungan/Kerugian Promo'];
var WARNA_TAG = {
  'PROMO': '#7C3AED', 'UNTUNG': '#15803D', 'RUGI': '#DC2626',
  'IMPAS': '#6B7280', 'MODAL BELUM DIISI': '#F97316',
  'ONGKIR LUNAS': '#15803D', 'ONGKIR BELUM LUNAS': '#DC2626',
  'GRATIS ONGKIR': '#2563EB'
};
var LEBAR_KOLOM = {
  'Tanggal': 130, 'Kode Pesanan': 120, 'Status': 90, 'Produk': 240,
  'Varian': 90, 'Qty': 60, 'Qty Terjual': 95, 'Harga Jual Satuan': 140,
  'Subtotal Jual': 130, 'Tag': 170, 'Diskon %': 85,
  'Potongan per Biji': 140, 'Total Potongan': 130,
  'Ongkir Dibayar Pembeli': 150,
  'Metode Pembayaran': 140, 'Jasa Kirim': 120, 'Modal per Biji': 130,
  'Total Modal': 130, 'Untung per Biji': 135, 'Total Keuntungan': 150,
  'Margin %': 90, 'Keterangan Modal': 300, 'Jumlah Pesanan': 125,
  'Item Terjual': 105, 'Omzet Produk': 140, 'Ongkir Terkumpul': 145,
  'Laba Kotor': 140, 'Rata-rata Laba per Pesanan': 190,
  'Biaya Lain': 125, 'Laba Bersih': 140, 'Omzet': 140,
  'Total Modal Terjual': 160, 'Stok Tersisa': 105,
  'Total Modal Stok': 155, 'Laba Penjualan Normal': 175,
  'Laba Promo': 125, 'Kerugian Promo': 140,
  'Harga Normal/Coret': 155, 'Harga Sesudah Diskon per Biji': 195,
  'Selisih Harga Diskon vs Modal per Biji': 230, 'Stok': 70,
  'Qty Terjual Selama Promo': 180,
  'Total Keuntungan/Kerugian Promo': 220, 'Label': 260,
  'Keterangan': 420
};

function doPost(e) {
  try {
    var data = JSON.parse(e.postData.contents);
    if (data.event) {
      // Kejadian realtime dari trigger database Supabase: catat ke
      // tab Log Realtime. Isi tab penjualan/laba diperbarui
      // aplikasi PASAR GELAP (kirim otomatis saat aplikasi terbuka).
      var ssLog = getOrCreateSpreadsheet_();
      var log = ssLog.getSheetByName('Log Realtime')
        || ssLog.insertSheet('Log Realtime');
      log.setTabColor('#9CA3AF');
      if (log.getLastRow() === 0) {
        log.appendRow(['changed_at', 'event', 'table', 'record_id']);
        log.getRange(1, 1, 1, 4).setBackground(WARNA.header)
          .setFontColor(WARNA.putih).setFontWeight('bold')
          .setHorizontalAlignment('center');
        log.setFrozenRows(1);
      }
      log.appendRow([data.changed_at || '', data.event || '',
                     data.table || '', data.record_id || '']);
      return jsonOut_({ ok: true, event_received: true });
    }
    var ss = getOrCreateSpreadsheet_();
    var exportedAt = data.exported_at || '';
    // Pertahankan Biaya Lain isian owner per tanggal sebelum
    // tab Ringkasan Laba ditulis ulang.
    var biayaLain = readBiayaLain_(ss);
    writeReportSheet_(ss, 'Penjualan', data.penjualan || [],
      PENJUALAN_HEADERS, exportedAt, '#22C55E', {
        sum: ['Qty', 'Subtotal Jual', 'Total Potongan',
              'Total Modal', 'Total Keuntungan'],
        // Total ongkir resmi dari tab Ongkir, bukan dijumlah
        // per item di sini (anti dobel hitung).
        marginFrom: ['Total Keuntungan', 'Subtotal Jual'],
        tagColumn: 'Tag'
      });
    writeReportSheet_(ss, 'Ringkasan Laba', data.ringkasan_laba || [],
      RINGKASAN_HEADERS, exportedAt, '#F97316', {
        // Baris TOTAL KESELURUHAN sudah ada di data (baris
        // terakhir): rumusnya ditulis ulang sebagai SUM asli.
        totalInData: true, biayaLain: biayaLain
      });
    writeReportSheet_(ss, 'Laba per Produk', data.laba_per_produk || [],
      LABA_PRODUK_HEADERS, exportedAt, '#14532D', {
        sum: ['Qty Terjual', 'Omzet', 'Total Modal Terjual',
              'Total Keuntungan', 'Stok Tersisa', 'Total Modal Stok'],
        marginFrom: ['Total Keuntungan', 'Omzet']
      });
    writeReportSheet_(ss, 'Promo & Diskon', data.promo_diskon || [],
      PROMO_HEADERS, exportedAt, '#7C3AED', {
        sum: ['Stok', 'Qty Terjual Selama Promo',
              'Total Keuntungan/Kerugian Promo'],
        tagColumn: 'Status'
      });
    writeReportSheet_(ss, 'Ongkir', data.ongkir || [],
      ONGKIR_HEADERS, exportedAt, '#2563EB', {
        sum: ['Ongkir Dibayar Pembeli'],
        tagColumn: 'Tag', ongkirSummary: true
      });
    var logSheet = ss.getSheetByName('Log Realtime');
    if (logSheet) logSheet.setTabColor('#9CA3AF');
    // Hapus tab format lama yang berisi data pembeli.
    ['Produk', 'Pesanan', 'Detail Pesanan', 'Ulasan'].forEach(function (name) {
      var old = ss.getSheetByName(name);
      if (old && ss.getSheets().length > 1) ss.deleteSheet(old);
    });
    return jsonOut_({
      ok: true,
      exported_at: exportedAt,
      penjualan: (data.penjualan || []).length,
      ringkasan_laba: (data.ringkasan_laba || []).length,
      laba_per_produk: (data.laba_per_produk || []).length,
      promo_diskon: (data.promo_diskon || []).length,
      ongkir: (data.ongkir || []).length,
      spreadsheet_url: ss.getUrl()
    });
  } catch (err) {
    return jsonOut_({ ok: false, error: String(err) });
  }
}

function getOrCreateSpreadsheet_() {
  var files = DriveApp.getFilesByName(SPREADSHEET_NAME);
  if (files.hasNext()) {
    return SpreadsheetApp.open(files.next());
  }
  return SpreadsheetApp.create(SPREADSHEET_NAME);
}

function colLetter_(col) {
  var s = '';
  while (col > 0) {
    var m = (col - 1) % 26;
    s = String.fromCharCode(65 + m) + s;
    col = Math.floor((col - 1) / 26);
  }
  return s;
}

function readBiayaLain_(ss) {
  var out = {};
  var sheet = ss.getSheetByName('Ringkasan Laba');
  if (!sheet || sheet.getLastRow() < 2) return out;
  var values = sheet.getDataRange().getValues();
  // Cari baris header (layout lama maupun baru sama-sama punya
  // header Tanggal + Biaya Lain), lalu baca baris di bawahnya.
  var headerRow = -1, biayaCol = -1;
  for (var r = 0; r < values.length; r++) {
    var idx = values[r].indexOf('Biaya Lain');
    if (values[r][0] === 'Tanggal' && idx !== -1) {
      headerRow = r; biayaCol = idx; break;
    }
  }
  if (headerRow === -1) return out;
  for (var i = headerRow + 1; i < values.length; i++) {
    var tanggal = values[i][0], biaya = values[i][biayaCol];
    if (tanggal && tanggal !== 'TOTAL KESELURUHAN' && tanggal !== 'TOTAL'
        && biaya !== '' && biaya !== null
        && typeof biaya === 'number') {
      out[String(tanggal)] = biaya;
    }
  }
  return out;
}

// Tulis satu tab laporan lengkap dengan judul, warna, banding,
// format Rupiah/persen, baris TOTAL berumus SUM, dan warna
// untung hijau / rugi merah.
function writeReportSheet_(ss, name, rows, headers, exportedAt,
                           tabColor, opts) {
  opts = opts || {};
  var sheet = ss.getSheetByName(name) || ss.insertSheet(name);
  sheet.setTabColor(tabColor);
  // Bersihkan isi + format + gabungan sel + filter lama.
  var oldFilter = sheet.getFilter();
  if (oldFilter) oldFilter.remove();
  sheet.clear();
  sheet.clearConditionalFormatRules();
  var nCol = headers.length;
  var isRingkasan = name === 'Ringkasan Laba';
  // Baris 1 judul, 2 subjudul, (Ringkasan: 3-4 kartu angka,
  // 5 kosong), lalu header, data, dan baris TOTAL.
  var headerRow = isRingkasan ? 6 : 4;
  var firstData = headerRow + 1;
  var lastData = firstData + rows.length - 1;
  var totalRow = opts.totalInData ? lastData : lastData + 1;
  if (rows.length === 0) { lastData = firstData - 1; totalRow = firstData; }

  // Judul laporan.
  sheet.getRange(1, 1, 1, nCol).merge()
    .setValue('PASAR GELAP — Laporan Laba Owner — ' + name)
    .setBackground(WARNA.judul).setFontColor(WARNA.putih)
    .setFontWeight('bold').setFontSize(16)
    .setVerticalAlignment('middle');
  sheet.setRowHeight(1, 36);
  sheet.getRange(2, 1, 1, nCol).merge()
    .setValue('Diexport: ' + exportedAt
      + '  •  Data penjualan & laba owner, tanpa data pembeli'
      + '  •  Modal dihitung per biji')
    .setBackground(WARNA.subjudul).setFontColor(WARNA.putih)
    .setFontSize(10).setFontStyle('italic')
    .setVerticalAlignment('middle');
  sheet.setRowHeight(2, 22);

  // Header kolom.
  sheet.getRange(headerRow, 1, 1, nCol).setValues([headers])
    .setBackground(WARNA.header).setFontColor(WARNA.putih)
    .setFontWeight('bold').setHorizontalAlignment('center')
    .setVerticalAlignment('middle').setWrap(true);
  sheet.setRowHeight(headerRow, 34);
  sheet.setFrozenRows(headerRow);

  // Baris data.
  if (rows.length) {
    var values = rows.map(function (row) {
      return headers.map(function (h) {
        var v = row[h];
        if (v === null || v === undefined) return '';
        if (typeof v === 'object') return JSON.stringify(v);
        return v;
      });
    });
    var dataRange = sheet.getRange(firstData, 1, rows.length, nCol);
    dataRange.setValues(values).setFontColor(WARNA.teks)
      .setVerticalAlignment('middle');
    // Banding selang-seling lembut.
    var backgrounds = values.map(function (_, i) {
      var bg = i % 2 === 1 ? WARNA.banding : WARNA.putih;
      return headers.map(function () { return bg; });
    });
    dataRange.setBackgrounds(backgrounds);
    // Rata kiri teks, rata kanan angka; format per kolom.
    headers.forEach(function (h, i) {
      var col = sheet.getRange(firstData, i + 1, rows.length, 1);
      if (KOLOM_UANG.indexOf(h) !== -1) {
        col.setNumberFormat('"Rp" #,##0')
          .setHorizontalAlignment('right');
      } else if (h === 'Margin %' || h === 'Diskon %') {
        col.setNumberFormat('0.00"%"').setHorizontalAlignment('right');
      } else if (['Qty', 'Qty Terjual', 'Jumlah Pesanan',
                  'Item Terjual', 'Stok Tersisa', 'Stok',
                  'Qty Terjual Selama Promo'].indexOf(h) !== -1) {
        col.setNumberFormat('#,##0').setHorizontalAlignment('right');
      } else if (h === 'Tanggal') {
        col.setHorizontalAlignment('center');
      } else {
        col.setHorizontalAlignment('left');
      }
    });
    // Garis batas tipis seluruh tabel.
    sheet.getRange(headerRow, 1, rows.length + 1, nCol)
      .setBorder(true, true, true, true, true, true,
                 WARNA.garis, SpreadsheetApp.BorderStyle.SOLID);
    // Filter aktif di header (tanpa baris TOTAL).
    var filterEnd = opts.totalInData ? lastData - 1 : lastData;
    if (filterEnd >= firstData) {
      sheet.getRange(headerRow, 1, filterEnd - headerRow + 1, nCol)
        .createFilter();
    }
  }

  // Baris TOTAL mencolok dengan rumus SUM asli sheet.
  if (rows.length) {
    var dailyFirst = firstData;
    var dailyLast = opts.totalInData ? lastData - 1 : lastData;
    if (!opts.totalInData) {
      sheet.getRange(totalRow, 1).setValue('TOTAL');
    }
    var sumCols = opts.sum || (isRingkasan
      ? ['Jumlah Pesanan', 'Item Terjual', 'Omzet Produk',
         'Ongkir Terkumpul', 'Total Modal', 'Laba Penjualan Normal',
         'Laba Promo', 'Kerugian Promo'] : []);
    if (dailyLast >= dailyFirst) {
      sumCols.forEach(function (h) {
        var idx = headers.indexOf(h);
        if (idx === -1) return;
        var letter = colLetter_(idx + 1);
        sheet.getRange(totalRow, idx + 1).setFormula(
          '=SUM(' + letter + dailyFirst + ':' + letter + dailyLast + ')');
      });
    }
    if (opts.marginFrom) {
      var mIdx = headers.indexOf('Margin %');
      var labaLetter = colLetter_(headers.indexOf(opts.marginFrom[0]) + 1);
      var omzetLetter = colLetter_(headers.indexOf(opts.marginFrom[1]) + 1);
      sheet.getRange(totalRow, mIdx + 1).setFormula(
        '=IF(' + omzetLetter + totalRow + '=0,0,'
        + labaLetter + totalRow + '/' + omzetLetter + totalRow + '*100)');
    }
    if (isRingkasan) {
      // Margin total, rata-rata laba, Biaya Lain total = jumlah
      // isian harian owner, Laba Bersih = Laba Kotor - Biaya Lain
      // di setiap baris (harian + total).
      for (var r = firstData; r <= totalRow; r++) {
        sheet.getRange(r, 10).setFormula('=G' + r + '+H' + r + '+I' + r);
        sheet.getRange(r, 11).setFormula(
          '=IF(D' + r + '=0,0,J' + r + '/D' + r + '*100)');
        sheet.getRange(r, 12).setFormula(
          '=IF(B' + r + '=0,0,J' + r + '/B' + r + ')');
        var tanggal = String(sheet.getRange(r, 1).getValue());
        if (r !== totalRow && opts.biayaLain
            && opts.biayaLain.hasOwnProperty(tanggal)) {
          sheet.getRange(r, 13).setValue(opts.biayaLain[tanggal]);
        }
        sheet.getRange(r, 14).setFormula('=J' + r + '-M' + r);
      }
      if (dailyLast >= dailyFirst) {
        sheet.getRange(totalRow, 13).setFormula(
          '=SUM(M' + dailyFirst + ':M' + dailyLast + ')');
      }
      writeKpiCards_(sheet, rows, totalRow);
    }
    var totalRange = sheet.getRange(totalRow, 1, 1, nCol);
    totalRange.setBackground(WARNA.total)
      .setFontColor(WARNA.totalTeks).setFontWeight('bold')
      .setVerticalAlignment('middle')
      .setBorder(true, true, true, true, true, true,
                 WARNA.garis, SpreadsheetApp.BorderStyle.SOLID);
    sheet.setRowHeight(totalRow, 26);
    headers.forEach(function (h, i) {
      var cell = sheet.getRange(totalRow, i + 1);
      if (KOLOM_UANG.indexOf(h) !== -1) {
        cell.setNumberFormat('"Rp" #,##0')
          .setHorizontalAlignment('right');
      } else if (h === 'Margin %' || h === 'Diskon %') {
        cell.setNumberFormat('0.00"%"').setHorizontalAlignment('right');
      } else if (['Qty', 'Qty Terjual', 'Jumlah Pesanan',
                  'Item Terjual', 'Stok Tersisa', 'Stok',
                  'Qty Terjual Selama Promo'].indexOf(h) !== -1) {
        cell.setNumberFormat('#,##0').setHorizontalAlignment('right');
      }
    });
  }

  // Tag berwarna: PROMO/UNTUNG/RUGI/ONGKIR LUNAS dll.
  if (rows.length && opts.tagColumn) {
    var tagIdx = headers.indexOf(opts.tagColumn);
    if (tagIdx !== -1) {
      for (var tr = firstData; tr <= lastData; tr++) {
        var tagCell = sheet.getRange(tr, tagIdx + 1);
        var tagValue = String(tagCell.getValue());
        if (WARNA_TAG[tagValue]) {
          tagCell.setBackground(WARNA_TAG[tagValue])
            .setFontColor(WARNA.putih).setFontWeight('bold')
            .setHorizontalAlignment('center');
        }
      }
    }
  }
  // Ringkasan ongkir di bawah baris TOTAL tab Ongkir.
  if (rows.length && opts.ongkirSummary) {
    var ongkirCol = colLetter_(headers.indexOf('Ongkir Dibayar Pembeli') + 1);
    var tagCol = colLetter_(headers.indexOf('Tag') + 1);
    var kodeCol = colLetter_(headers.indexOf('Kode Pesanan') + 1);
    var rangeOngkir = ongkirCol + firstData + ':' + ongkirCol + lastData;
    var rangeTag = tagCol + firstData + ':' + tagCol + lastData;
    var summaryRows = [
      ['TOTAL ONGKIR KESELURUHAN', '=SUM(' + rangeOngkir + ')', '"Rp" #,##0'],
      ['TOTAL ONGKIR LUNAS',
       '=SUMIF(' + rangeTag + ',"ONGKIR LUNAS",' + rangeOngkir + ')',
       '"Rp" #,##0'],
      ['TOTAL ONGKIR BELUM LUNAS',
       '=SUMIF(' + rangeTag + ',"ONGKIR BELUM LUNAS",' + rangeOngkir + ')',
       '"Rp" #,##0'],
      ['JUMLAH PESANAN GRATIS ONGKIR',
       '=COUNTIF(' + rangeTag + ',"GRATIS ONGKIR")', '#,##0'],
      ['RATA-RATA ONGKIR PER PESANAN',
       '=IF(COUNTA(' + kodeCol + firstData + ':' + kodeCol + lastData
         + ')=0,0,SUM(' + rangeOngkir + ')/COUNTA('
         + kodeCol + firstData + ':' + kodeCol + lastData + '))',
       '"Rp" #,##0']
    ];
    summaryRows.forEach(function (row, i) {
      var r = totalRow + 2 + i;
      sheet.getRange(r, 1, 1, 4).merge().setValue(row[0])
        .setBackground(WARNA.judul).setFontColor(WARNA.putih)
        .setFontWeight('bold').setVerticalAlignment('middle');
      sheet.getRange(r, 5).setFormula(row[1])
        .setBackground(WARNA.kartu).setFontWeight('bold')
        .setNumberFormat(row[2]).setHorizontalAlignment('right')
        .setVerticalAlignment('middle');
      sheet.setRowHeight(r, 24);
    });
  }

  // Untung positif hijau, rugi negatif merah.
  if (rows.length) {
    var rules = [];
    headers.forEach(function (h, i) {
      if (KOLOM_UNTUNG.indexOf(h) === -1) return;
      var range = sheet.getRange(firstData, i + 1,
                                 totalRow - firstData + 1, 1);
      rules.push(SpreadsheetApp.newConditionalFormatRule()
        .whenNumberGreaterThan(0).setFontColor(WARNA.positif)
        .setBold(true).setRanges([range]).build());
      rules.push(SpreadsheetApp.newConditionalFormatRule()
        .whenNumberLessThan(0).setFontColor(WARNA.negatif)
        .setBold(true).setRanges([range]).build());
    });
    sheet.setConditionalFormatRules(rules);
  }

  // Lebar kolom sesuai isi; produk lebih lebar.
  headers.forEach(function (h, i) {
    sheet.setColumnWidth(i + 1, LEBAR_KOLOM[h] || 130);
  });
  // Print setup landscape + fit to width bila didukung.
  try {
    if (sheet.getPageSetup) {
      var setup = sheet.getPageSetup();
      if (setup.setOrientation) setup.setOrientation('landscape');
      if (setup.setFitToWidth) setup.setFitToWidth(1);
      if (setup.setFitToHeight) setup.setFitToHeight(0);
    }
  } catch (err) { /* print setup opsional */ }
}

// Kartu angka utama di atas tab Ringkasan Laba.
function writeKpiCards_(sheet, rows, totalRow) {
  var total = null;
  rows.forEach(function (row) {
    if (row['Tanggal'] === 'TOTAL KESELURUHAN') total = row;
  });
  if (!total) return;
  var cards = [
    ['OMZET', total['Omzet Produk'] || 0, '"Rp" #,##0', '#15803D'],
    ['TOTAL MODAL TERJUAL', total['Total Modal'] || 0,
     '"Rp" #,##0', '#14532D'],
    ['LABA KOTOR', '=J' + totalRow, '"Rp" #,##0', '#F97316'],
    ['KERUGIAN PROMO', '=I' + totalRow, '"Rp" #,##0', '#DC2626'],
    ['LABA BERSIH', '=N' + totalRow, '"Rp" #,##0', '#0B2E1F'],
    ['MARGIN', '=K' + totalRow, '0.00"%"', '#15803D'],
    ['TOTAL ONGKIR', '=E' + totalRow, '"Rp" #,##0', '#2563EB']
  ];
  // Tujuh kartu, masing-masing selebar 2 kolom (A-N).
  var spans = [[1, 2], [3, 2], [5, 2], [7, 2], [9, 2], [11, 2], [13, 2]];
  cards.forEach(function (card, i) {
    var col = spans[i][0], width = spans[i][1];
    sheet.getRange(3, col, 1, width).merge().setValue(card[0])
      .setBackground(card[3]).setFontColor(WARNA.putih)
      .setFontWeight('bold').setFontSize(10)
      .setHorizontalAlignment('center').setVerticalAlignment('middle');
    var valueRange = sheet.getRange(4, col, 1, width).merge()
      .setBackground(WARNA.kartu).setFontWeight('bold')
      .setFontSize(14).setHorizontalAlignment('center')
      .setVerticalAlignment('middle').setNumberFormat(card[2]);
    if (typeof card[1] === 'string' && card[1].charAt(0) === '=') {
      valueRange.setFormula(card[1]);
    } else {
      valueRange.setValue(card[1]);
    }
  });
  sheet.setRowHeight(3, 20);
  sheet.setRowHeight(4, 30);
  sheet.setRowHeight(5, 8);
}

function jsonOut_(obj) {
  return ContentService
    .createTextOutput(JSON.stringify(obj))
    .setMimeType(ContentService.MimeType.JSON);
}
```

</details>

## Pembayaran

Pembayaran manual yang dikelola admin: **COD**, **QRIS** statik,
dan **Transfer Bank** (sakelar aktif/nonaktif di Pengaturan
Admin). Ongkir dibayar dulu via QRIS/transfer termasuk pesanan
COD; QRIS/Transfer membayar total produk+ongkir sekarang.
Pesanan mencatat metode pembayaran, jasa kirim, ongkir, nominal
bayar sekarang, nominal bayar nanti, dan status pembayaran
(`pending` / `shipping_paid` ongkir COD lunas / `paid` lunas);
admin bisa menandai ongkir/total sudah dibayar di Pesanan Masuk.
Struktur ini siap disambung payment gateway (mis. Midtrans via
Supabase Edge Function, server key hanya di server) kemudian
tanpa mengubah aplikasi secara besar.

## Teknis

- Paket `com.dwda.pasargelap`, versi 1.0.7, Android 8.0+ (API 26),
  target API 35, arsitektur arm64-v8a + armeabi-v7a.
- UI digambar Rust dengan OpenGL ES di atas NativeActivity; keyboard
  teks in-app Rust. Glue Java hanya dua kelas tipis: `MainActivity`
  (meneruskan window insets ke Rust dan membuka pemilih gambar
  sistem untuk upload produk) dan `ApkProvider` (content:// untuk
  installer update). Tidak ada logika bisnis/UI di Java/Kotlin,
  tidak ada WebView.
- HTTPS ke Supabase REST/Auth dan GitHub (redirect rilis) dari Rust lewat JNI
  `HttpURLConnection`; clipboard Android (tempel/salin) juga lewat
  JNI `ClipboardManager`. Hanya anon/publishable key yang disimpan
  lokal di HP; tidak ada server key di APK.
- Izin Android hanya Internet dan install packages (untuk update).
- Data lokal (keranjang, pesanan, produk, pengaturan)
  disimpan sebagai JSON di penyimpanan internal aplikasi.

## Lisensi / kredit

Dibuat oleh **Duha / DWDA**. Produk contoh di mode demo/seed hanya
contoh katalog umum.
