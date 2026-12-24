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
  Keranjang, Pesanan, Akun, Admin Toko, Pesanan Masuk) bisa
  **ditarik ke bawah untuk refresh** saat posisi scroll paling atas:
  indikator "Tarik untuk refresh" → "Lepaskan untuk refresh" →
  spinner "Memperbarui…". Refresh memuat ulang data lokal terbaru,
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
  penerima, subtotal + ongkir (gratis ongkir belanja ≥ Rp500.000),
  pembayaran **COD / Transfer Bank / QRIS manual**, nomor pesanan
  otomatis.
- **Pesanan** — daftar order dengan status Menunggu Pembayaran,
  Diproses, Dikirim, Selesai, Dibatalkan.
- **Akun** — mode tamu (belanja langsung tanpa login), login/daftar
  Supabase, Pengaturan Supabase, Cek Update, masuk Admin.
- **Admin toko** — PIN lokal (awal `1234`, bisa diganti di aplikasi)
  dan/atau role admin Supabase: tambah/edit/hapus produk (nama,
  kategori, harga, harga coret, stok, deskripsi, URL foto, varian),
  lihat pesanan masuk + ubah status, ringkasan produk/pesanan/omzet.
- **Mode demo lokal** — tanpa Supabase pun aplikasi langsung bisa
  dipakai: produk contoh, keranjang, checkout, pesanan, dan admin
  lokal tersimpan di HP dan bertahan setelah aplikasi ditutup.
- **Auto-update** — cek rilis GitHub terbaru sesudah beranda stabil
  15 detik (hanya sekali per pembukaan) lewat redirect halaman
  rilis, tanpa bergantung API GitHub yang bisa kena batas 403;
  versi baru diunduh dan diinstall dari dalam aplikasi. Kegagalan
  cek update tidak menampilkan kode error mentah dan tidak
  mengganggu belanja.
- **Tempel & salin clipboard** — semua kolom input (Project URL,
  publishable key, login/daftar, pencarian, checkout, form admin,
  PIN) bisa ditempel dari clipboard: ketuk kolom lalu tombol
  **Tempel** di keyboard, atau **tekan lama** kolomnya. Tombol
  **Salin** menyalin isi kolom aktif. Tempelan dirapikan otomatis
  (spasi/baris baru URL & key dibuang, PIN hanya menerima digit).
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
   `order_items`, `profiles`, Row Level Security yang aman (publik
   hanya membaca produk aktif, customer hanya order miliknya, admin
   mengelola produk/order), bucket Storage `product-images`
   (baca publik, tulis admin), dan seed 10 produk contoh.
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

Login ulang di aplikasi; menu Admin Toko terbuka tanpa PIN dan
perubahan produk/status order terkirim ke Supabase. Foto produk bisa
diunggah ke bucket `product-images` lalu URL publiknya ditempel ke
kolom URL foto saat edit produk.

## Pembayaran

MVP memakai pembayaran manual: **COD** (bayar di tempat),
**Transfer Bank**, dan **QRIS manual** dengan status menunggu
pembayaran/konfirmasi admin. Struktur `payment_method` +
`payment_status` sudah disiapkan agar payment gateway (mis. Midtrans
via Supabase Edge Function, server key hanya di server) bisa
ditambahkan kemudian tanpa mengubah aplikasi secara besar.

## Teknis

- Paket `com.dwda.pasargelap`, versi 1.0.5, Android 8.0+ (API 26),
  target API 35, arsitektur arm64-v8a + armeabi-v7a.
- UI digambar Rust dengan OpenGL ES di atas NativeActivity; keyboard
  teks in-app Rust. Glue Java hanya dua kelas tipis: `MainActivity`
  (meneruskan window insets status/navigation bar/cutout ke Rust)
  dan `ApkProvider` (content:// untuk installer update). Tidak ada
  logika bisnis/UI di Java/Kotlin, tidak ada WebView.
- HTTPS ke Supabase REST/Auth dan GitHub (redirect rilis) dari Rust lewat JNI
  `HttpURLConnection`; clipboard Android (tempel/salin) juga lewat
  JNI `ClipboardManager`. Hanya anon/publishable key yang disimpan
  lokal di HP; tidak ada server key di APK.
- Izin Android hanya Internet dan install packages (untuk update).
- Data lokal (keranjang, pesanan, produk admin, pengaturan, PIN)
  disimpan sebagai JSON di penyimpanan internal aplikasi.

## Lisensi / kredit

Dibuat oleh **Duha / DWDA**. Produk contoh di mode demo/seed hanya
contoh katalog umum.
