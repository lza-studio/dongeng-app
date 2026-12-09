// ===== Pengaturan aplikasi Worksheet Anak + Coding =====
// Isi dari Supabase > Project Settings > API
const SUPABASE_URL = "https://dslpbvwqzikkzdhtysdq.supabase.co";
const SUPABASE_ANON_KEY = "sb_publishable_FHMpw4cdkECVQfKqknF3tw_RbLy7cg0";

// Nama aplikasi (dipakai di pesan WhatsApp)
const APP_NAME = "Worksheet Anak + Coding";

// Nomor WA penjual untuk tombol "Hubungi admin" (format 62...)
const ADMIN_WA = "6282318499690";

// Paket: nama, harga (rupiah), keterangan, dan jumlah kategori yang dipilih admin
// (kategori: 0 = semua kategori)
const PAKET = {
  A: { nama: "Paket A", harga: 80000,  detail: "Pilih 2 kategori", kategori: 2 },
  B: { nama: "Paket B", harga: 100000, detail: "Pilih 3 kategori", kategori: 3 },
  C: { nama: "Paket C", harga: 150000, detail: "Semua kategori",   kategori: 0 }
};
