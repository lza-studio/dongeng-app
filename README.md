# Worksheet Anak + Coding

Aplikasi web (PWA) berisi dongeng, worksheet, mewarnai, dan belajar coding untuk anak PAUD, TK, dan SD kelas 1–3.
Anak bisa mengisi jawaban dan mewarnai langsung di HP, tablet, atau TV. Akses dibuka per paket oleh admin.

- **Frontend:** satu file `index.html` (HTML + CSS + JS biasa, tanpa build)
- **Backend:** Supabase (Auth, tabel `profiles` / `buku` / `progres` / `isian`, Storage bucket `dongeng`)
- **Hosting:** Vercel atau Netlify, langsung dari GitHub

## Isi folder

| File | Kegunaan |
|---|---|
| `index.html` | Seluruh aplikasi |
| `config.js` | **Pengaturan:** URL & key Supabase, nomor WA admin, nama & harga paket |
| `sw.js` | Service worker: cache supaya cepat dan bisa dibuka offline |
| `manifest.webmanifest` | Supaya bisa dipasang di layar utama HP |
| `banner.jpg` | Gambar di halaman login & saat link dibagikan (1200×630) |
| `icon-*.png`, `apple-touch-icon.png`, `favicon.png` | Ikon aplikasi |
| `supabase/schema.sql` | Struktur lengkap database (dokumentasi / project baru) |
| `supabase/update-2026-12.sql` | Update yang perlu dijalankan sekali di project yang sudah ada |

## Mengganti harga atau paket

Edit `config.js` pada bagian `PAKET`. `kategori` adalah jumlah kategori yang dipilih admin (0 = semua kategori).
Kalau kamu menambah paket "semua kategori" selain C, ubah juga fungsi `can_read_file` di Supabase (lihat `schema.sql`).

## Pengaturan Supabase yang wajib

1. **SQL Editor:** jalankan `supabase/update-2026-12.sql` sekali. Ini dibutuhkan untuk sinkron isian dan menu admin **Kelola isi**.
2. **Authentication → URL Configuration:**
   - *Site URL* = alamat aplikasimu, misal `https://worksheet-anak.vercel.app`
   - *Redirect URLs* = tambahkan alamat yang sama. Ini dibutuhkan untuk link **Lupa kata sandi**.
3. Di `index.html`, ganti `GANTI-DOMAIN-KAMU` (2 tempat, di tag `og:image` dan `og:url`) dengan domain aplikasimu,
   supaya gambar muncul saat link dibagikan di WhatsApp.

## Cara kerja akses

- Pendaftar baru berstatus `pending`. Admin menyetujui di tab **Anggota**, lalu memilih paket dan kategori.
- Isi bertanda **Coba gratis** bisa dibuka semua akun yang sudah login.
- PDF dikunci di server (fungsi `can_read_file` + RLS Storage). Tombol di aplikasi hanya tampilan.
- Isian dan warna disimpan di HP dulu (localStorage / IndexedDB), lalu disinkronkan ke tabel `isian`. Saat dibuka di perangkat lain, data terbaru yang dipakai.

## Menambah isi baru

Login sebagai admin, buka tab **Kelola isi**, lalu tekan **+ Tambah isi baru**.
Isi judul dan kategori, pilih PDF dan sampul, lalu simpan. Jumlah halaman terisi otomatis, dan sampul otomatis diperkecil.
File disimpan di bucket `dongeng` pada folder `buku/<id>/`.

## Update aplikasi

Setiap kali `sw.js` berubah, naikkan versinya (`const V='lza-v…'`) supaya HP pengguna memuat versi terbaru.
