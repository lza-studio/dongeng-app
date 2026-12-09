-- =====================================================================
-- UPDATE Desember 2026 — JALANKAN SEKALI di Supabase > SQL Editor
-- Aman dijalankan berulang (tidak menghapus data).
-- Isinya:
--   1. Tabel "isian"  : sinkron isian keyboard & warna antar HP/TV
--   2. ADMIN KELOLA ISI: izin admin menambah/mengubah/menghapus buku
--                        dan mengunggah/menghapus file di bucket "dongeng"
-- =====================================================================

-- ---------- 1. SINKRON ISIAN & WARNA ----------
create table if not exists public.isian (
  user_id  uuid not null references auth.users(id) on delete cascade,
  buku_id  text not null,
  fields   jsonb not null default '[]'::jsonb,   -- jawaban yang diketik
  draw     jsonb not null default '{}'::jsonb,   -- coretan warna per halaman
  diubah   timestamptz not null default now(),
  primary key (user_id, buku_id)
);
alter table public.isian enable row level security;

drop policy if exists "isian baca sendiri"   on public.isian;
drop policy if exists "isian tambah sendiri" on public.isian;
drop policy if exists "isian ubah sendiri"   on public.isian;
drop policy if exists "isian hapus sendiri"  on public.isian;
create policy "isian baca sendiri"   on public.isian for select to authenticated using (user_id = auth.uid());
create policy "isian tambah sendiri" on public.isian for insert to authenticated with check (user_id = auth.uid());
create policy "isian ubah sendiri"   on public.isian for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "isian hapus sendiri"  on public.isian for delete to authenticated using (user_id = auth.uid());

-- ---------- 2. ADMIN KELOLA ISI ----------
-- Tabel buku: hanya admin yang boleh tambah / ubah / hapus
drop policy if exists "buku admin tambah" on public.buku;
drop policy if exists "buku admin ubah"   on public.buku;
drop policy if exists "buku admin hapus"  on public.buku;
create policy "buku admin tambah" on public.buku for insert to authenticated with check (public.is_admin());
create policy "buku admin ubah"   on public.buku for update to authenticated using (public.is_admin()) with check (public.is_admin());
create policy "buku admin hapus"  on public.buku for delete to authenticated using (public.is_admin());

-- Bucket "dongeng": admin boleh lihat semua, unggah, ganti, hapus file
drop policy if exists "dongeng admin lihat"  on storage.objects;
drop policy if exists "dongeng admin unggah" on storage.objects;
drop policy if exists "dongeng admin ubah"   on storage.objects;
drop policy if exists "dongeng admin hapus"  on storage.objects;
create policy "dongeng admin lihat"  on storage.objects for select to authenticated using (bucket_id = 'dongeng' and public.is_admin());
create policy "dongeng admin unggah" on storage.objects for insert to authenticated with check (bucket_id = 'dongeng' and public.is_admin());
create policy "dongeng admin ubah"   on storage.objects for update to authenticated using (bucket_id = 'dongeng' and public.is_admin()) with check (bucket_id = 'dongeng' and public.is_admin());
create policy "dongeng admin hapus"  on storage.objects for delete to authenticated using (bucket_id = 'dongeng' and public.is_admin());
