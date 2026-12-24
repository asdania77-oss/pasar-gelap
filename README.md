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
  penerima, subtotal + ongkir (gratis ongkir belanja ≥ Rp500.000),
  pembayaran **COD / Transfer Bank / QRIS manual**, nomor pesanan
  otomatis.
- **Pesanan** — daftar order dengan status Menunggu Pembayaran,
  Diproses, Dikirim, Selesai, Dibatalkan.
- **Akun** — mode tamu (belanja langsung tanpa login), login/daftar
  Supabase, Pengaturan Supabase, Cek Update.
- **Pengaturan Admin** — menu khusus yang **hanya muncul untuk akun
  login dengan role admin** dari Supabase `profiles`; tamu dan user
  biasa tidak melihat menu admin sama sekali, dan logout
  menghilangkannya seketika. Isinya: tambah/edit/hapus produk (nama,
  kategori, harga, harga coret, stok, deskripsi, varian), lihat
  pesanan masuk + ubah status, ringkasan produk/pesanan/omzet.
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
- **Export data lengkap (admin)** — di Pengaturan Admin ada
  bagian **Export Data**: **Export CSV Lengkap** (satu file CSV
  bertanda bagian Produk/Pesanan/Detail Pesanan/Ulasan, disimpan
  lewat pemilih file Android, siap diimpor ke Google Sheets)
  dan **Kirim Sekarang ke Google Sheet** lewat Google Apps
  Script web app milik admin (tanpa kredensial Google tertanam
  di aplikasi). Data diambil terbaru dari Supabase memakai sesi
  admin; export berisi data pelanggan, simpan baik-baik.
- **Realtime Google Sheet (admin)** — sakelar di Export Data:
  saat menyala dan aplikasi terbuka, perubahan data Supabase
  dipantau ringan tiap 30 detik dan export lengkap dikirim
  otomatis ke Google Sheet (dengan debounce anti-spam, status
  Terhubung/Terputus + waktu kirim terakhir). Di server, trigger
  database (pg_net) juga mengirim kejadian ringkas ke Apps
  Script yang dicatat di tab Log Realtime. Batasnya: isi tab
  data lengkap diperbarui aplikasi, jadi bila aplikasi tertutup
  lama, pembaruan lengkap menunggu aplikasi dibuka lagi
  (kejadian tetap tercatat di log).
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

Login ulang di aplikasi; menu **Pengaturan Admin** muncul khusus
untuk akun itu (user biasa/tamu tidak melihatnya) dan perubahan
produk/status order terkirim ke Supabase. Foto produk dipilih
langsung dari galeri HP di form produk dan terupload otomatis ke
bucket `product-images` saat produk disimpan.

## Export ke Google Sheet (admin)

Jalur tanpa setup: **Pengaturan Admin → Export Data → Export CSV
Lengkap**, simpan file-nya (mis. ke Google Drive), lalu di Google
Sheets pilih File → Import. CSV-nya satu file bertanda bagian
Produk, Pesanan, Detail Pesanan, dan Ulasan.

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
   Drive akunmu dengan tab Produk, Pesanan, Detail Pesanan,
   Ulasan; export berikutnya mengganti isi lama.
5. Nyalakan sakelar **Realtime Google Sheet** untuk kirim
   otomatis saat data berubah selama aplikasi terbuka. Sakelar
   dan URL tercatat di tabel `store_settings` Supabase (hanya
   admin yang bisa membaca/menulisnya lewat RLS) dan trigger
   database mengirim kejadian ke tab Log Realtime.

<details>
<summary>Kode Apps Script (sama dengan tombol Salin di aplikasi)</summary>

```javascript
// PASAR GELAP — penerima export ke Google Sheet.
// Cara pakai:
// 1. Buka script.google.com -> New project, hapus isi Code.gs,
//    tempel seluruh kode ini.
// 2. Deploy -> New deployment -> Web app.
//    Execute as: Me. Who has access: Anyone.
// 3. Salin URL Web app (berakhiran /exec), tempel di aplikasi
//    PASAR GELAP: Akun -> Pengaturan Admin -> Export Data ->
//    URL Google Apps Script -> Simpan.
// 4. Ketuk "Export ke Google Sheet" di aplikasi. Sheet dibuat
//    otomatis di Google Drive akunmu dengan tab Produk, Pesanan,
//    Detail Pesanan, Ulasan. Export berikutnya mengganti isi lama.
var SPREADSHEET_NAME = 'PASAR GELAP Export';

function doPost(e) {
  try {
    var data = JSON.parse(e.postData.contents);
    if (data.event) {
      // Kejadian realtime dari trigger database Supabase: catat ke
      // tab Log Realtime. Isi tab data lengkap diperbarui aplikasi
      // PASAR GELAP (export lengkap otomatis saat aplikasi terbuka).
      var ssLog = getOrCreateSpreadsheet_();
      var log = ssLog.getSheetByName('Log Realtime')
        || ssLog.insertSheet('Log Realtime');
      if (log.getLastRow() === 0) {
        log.appendRow(['changed_at', 'event', 'table', 'record_id']);
      }
      log.appendRow([data.changed_at || '', data.event || '',
                     data.table || '', data.record_id || '']);
      return jsonOut_({ ok: true, event_received: true });
    }
    var ss = getOrCreateSpreadsheet_();
    writeSheet_(ss, 'Produk', data.products || []);
    writeSheet_(ss, 'Pesanan', data.orders || []);
    writeSheet_(ss, 'Detail Pesanan', data.order_items || []);
    writeSheet_(ss, 'Ulasan', data.reviews || []);
    return jsonOut_({
      ok: true,
      exported_at: data.exported_at || '',
      products: (data.products || []).length,
      orders: (data.orders || []).length,
      order_items: (data.order_items || []).length,
      reviews: (data.reviews || []).length,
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

function writeSheet_(ss, name, rows) {
  var sheet = ss.getSheetByName(name) || ss.insertSheet(name);
  sheet.clearContents();
  if (!rows.length) {
    sheet.getRange(1, 1).setValue('(belum ada data)');
    return;
  }
  var headers = [];
  rows.forEach(function (row) {
    Object.keys(row).forEach(function (k) {
      if (headers.indexOf(k) === -1) headers.push(k);
    });
  });
  var values = [headers];
  rows.forEach(function (row) {
    values.push(headers.map(function (h) {
      var v = row[h];
      if (v === null || v === undefined) return '';
      if (typeof v === 'object') return JSON.stringify(v);
      return v;
    }));
  });
  sheet.getRange(1, 1, values.length, headers.length).setValues(values);
  sheet.getRange(1, 1, 1, headers.length).setFontWeight('bold');
  sheet.setFrozenRows(1);
}

function jsonOut_(obj) {
  return ContentService
    .createTextOutput(JSON.stringify(obj))
    .setMimeType(ContentService.MimeType.JSON);
}
```

</details>

## Pembayaran

MVP memakai pembayaran manual: **COD** (bayar di tempat),
**Transfer Bank**, dan **QRIS manual** dengan status menunggu
pembayaran/konfirmasi admin. Struktur `payment_method` +
`payment_status` sudah disiapkan agar payment gateway (mis. Midtrans
via Supabase Edge Function, server key hanya di server) bisa
ditambahkan kemudian tanpa mengubah aplikasi secara besar.

## Teknis

- Paket `com.dwda.pasargelap`, versi 1.0.6, Android 8.0+ (API 26),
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
