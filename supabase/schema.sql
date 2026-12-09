-- =====================================================================
-- STRUKTUR LENGKAP DATABASE — Worksheet Anak + Coding
-- Untuk DOKUMENTASI / membuat project Supabase BARU dari nol.
-- JANGAN dijalankan di project yang sudah berjalan (trigger bisa dobel).
-- Untuk project yang sudah ada cukup jalankan: update-2026-12.sql
-- Urutan untuk project baru: file ini dulu, lalu update-2026-12.sql
-- =====================================================================

-- ---------- TABEL ----------
create table if not exists public.profiles (
  id             uuid primary key references auth.users(id) on delete cascade,
  nama           text not null,
  email          text,
  wa             text,
  status         text not null default 'pending',   -- pending | approved | rejected
  paket          text,                              -- A | B | C (lihat config.js)
  kategori_akses text[] not null default '{}',      -- kategori terbuka untuk paket A/B
  is_admin       boolean not null default false,
  created_at     timestamptz default now()
);

create table if not exists public.buku (
  id         text primary key,
  judul      text not null,
  pesan      text,
  kategori   text not null default 'Dongeng',
  usia       text[] not null default '{}',          -- PAUD | TK | SD
  halaman    integer,
  urut       integer not null default 0,
  level      integer not null default 1,            -- (lama, tidak dipakai aplikasi)
  file_path  text,                                  -- path PDF di bucket "dongeng"
  cover_path text,                                  -- path sampul di bucket "dongeng"
  link_url   text,                                  -- link luar (kalau tanpa PDF)
  gratis     boolean not null default false,
  segera     boolean not null default false,
  baru       boolean not null default false
);

create table if not exists public.progres (
  user_id uuid not null references auth.users(id) on delete cascade,
  buku_id text not null,
  stiker  text not null,
  dibuat  timestamptz not null default now()
);

-- ---------- FUNGSI BANTU ----------
create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path to 'public' as $$
  select coalesce((select is_admin from profiles where id = auth.uid()), false)
$$;

create or replace function public.is_approved() returns boolean
language sql stable security definer set search_path to 'public' as $$
  select coalesce((select status = 'approved' from profiles where id = auth.uid()), false)
$$;

-- Siapa boleh mengunduh file di bucket "dongeng":
--  sampul = semua akun login; PDF gratis = semua akun login;
--  PDF lain = admin, atau anggota approved dengan paket C / kategori sesuai.
-- CATATAN: paket "semua kategori" ditulis 'C' di sini. Kalau di config.js
-- kamu menambah paket semua-kategori lain, tambahkan juga di baris p.paket.
create or replace function public.can_read_file(fname text) returns boolean
language sql stable security definer set search_path to 'public' as $$
  select auth.uid() is not null and (
    exists (select 1 from buku b where b.cover_path = fname)
    or exists (select 1 from buku b where b.file_path = fname and b.gratis)
    or exists (
      select 1 from buku b join profiles p on p.id = auth.uid()
      where b.file_path = fname
        and (p.is_admin or (p.status = 'approved' and (p.paket = 'C' or b.kategori = any (p.kategori_akses))))
    )
  )
$$;

-- Profil otomatis dibuat saat orang mendaftar
create or replace function public.handle_new_user() returns trigger
language plpgsql security definer set search_path to 'public' as $$
begin
  insert into profiles (id, nama, wa, email)
  values (new.id, coalesce(new.raw_user_meta_data->>'nama', 'Tanpa nama'), new.raw_user_meta_data->>'wa', new.email);
  return new;
end $$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
  for each row execute function public.handle_new_user();

-- ---------- RLS ----------
alter table public.profiles enable row level security;
alter table public.buku     enable row level security;
alter table public.progres  enable row level security;

create policy "lihat profil sendiri atau admin" on public.profiles for select using (id = auth.uid() or is_admin());
create policy "admin ubah profil"               on public.profiles for update using (is_admin()) with check (is_admin());
-- (sengaja TIDAK ada izin update untuk pengguna biasa: supaya tidak bisa membuka paket sendiri)

create policy "buku dilihat semua akun login" on public.buku for select to authenticated using (true);

create policy "progres baca sendiri"   on public.progres for select to authenticated using (user_id = auth.uid());
create policy "progres tambah sendiri" on public.progres for insert to authenticated with check (user_id = auth.uid());

-- ---------- STORAGE ----------
insert into storage.buckets (id, name, public) values ('dongeng', 'dongeng', false)
  on conflict (id) do nothing;
create policy "dongeng baca sesuai paket" on storage.objects for select to authenticated
  using (bucket_id = 'dongeng' and can_read_file(name));

-- ---------- ADMIN PERTAMA ----------
-- Setelah kamu mendaftar di aplikasi, jadikan akunmu admin:
-- update public.profiles set is_admin = true, status = 'approved' where email = 'emailkamu@contoh.com';
