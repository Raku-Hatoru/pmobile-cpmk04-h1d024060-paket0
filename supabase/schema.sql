-- ============================================================================
-- Skema Database: Booking Konsultasi Dosen (CPMK 04 - Paket 10)
-- Jalankan skrip ini di SQL Editor Supabase pada project baru.
-- ============================================================================

-- 1. Tabel referensi dosen (dibaca user yang login, dikelola lewat seed/dashboard)
create table public.dosen (
  id         bigint generated always as identity primary key,
  nama       text not null check (char_length(nama) between 3 and 80),
  kode       text not null unique check (char_length(kode) between 2 and 10),
  bidang     text not null check (char_length(bidang) between 3 and 80),
  created_at timestamptz not null default now()
);

-- 2. Tabel booking konsultasi mahasiswa
create table public.booking (
  id         bigint generated always as identity primary key,
  user_id    uuid not null default auth.uid() references auth.users(id) on delete cascade,
  dosen_id   bigint not null references public.dosen(id) on delete restrict,
  -- Hanya hari kerja Senin (1) sampai Jumat (5)
  tanggal    date not null check (extract(isodow from tanggal) between 1 and 5),
  sesi       text not null check (sesi in ('08.00', '10.00', '13.00', '15.00')),
  topik      text not null check (char_length(btrim(topik)) between 5 and 100),
  status     text not null default 'menunggu'
             check (status in ('menunggu', 'dikonfirmasi', 'selesai', 'batal')),
  created_at timestamptz not null default now()
);

-- 3. Anti-bentrok lintas user (Keputusan D1) dan index query daftar per user
-- Unique index parsial mengecualikan status 'batal' agar slot yang dibatalkan bisa dipesan ulang.
create unique index booking_slot_unik
  on public.booking (dosen_id, tanggal, sesi)
  where status <> 'batal';

create index booking_user_tanggal_idx
  on public.booking (user_id, tanggal desc);

-- 4. Validasi tanggal tidak boleh di masa lalu menurut zona waktu WIB (Asia/Jakarta)
-- Menggunakan trigger karena CHECK constraint tidak boleh memakai fungsi non-immutable seperti now().
create or replace function public.booking_validate()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  if (tg_op = 'INSERT' or new.tanggal is distinct from old.tanggal)
     and new.tanggal < (now() at time zone 'Asia/Jakarta')::date then
    raise exception 'Tanggal booking tidak boleh di masa lalu';
  end if;
  return new;
end;
$$;

create trigger trg_booking_validate
  before insert or update on public.booking
  for each row
  execute function public.booking_validate();

-- 5. Row Level Security (RLS)
alter table public.dosen   enable row level security;
alter table public.booking enable row level security;

-- Semua user yang login boleh membaca daftar dosen
create policy dosen_select_login
  on public.dosen
  for select
  to authenticated
  using (true);

-- User hanya boleh membaca booking miliknya sendiri
create policy booking_select_own
  on public.booking
  for select
  to authenticated
  using (auth.uid() = user_id);

-- User hanya boleh membuat booking atas namanya sendiri dengan status awal 'menunggu'
create policy booking_insert_own
  on public.booking
  for insert
  to authenticated
  with check (auth.uid() = user_id and status = 'menunggu');

-- User hanya boleh mengubah atau membatalkan booking miliknya saat status masih 'menunggu'
create policy booking_update_own
  on public.booking
  for update
  to authenticated
  using (auth.uid() = user_id and status = 'menunggu')
  with check (auth.uid() = user_id and status in ('menunggu', 'batal'));

-- User hanya boleh menghapus booking miliknya yang berstatus 'menunggu' atau 'batal' (Keputusan D3)
create policy booking_delete_own
  on public.booking
  for delete
  to authenticated
  using (auth.uid() = user_id and status in ('menunggu', 'batal'));

-- 6. Fungsi RPC untuk mengecek sesi yang sudah terisi tanpa membuka data booking user lain
-- SECURITY DEFINER berjalan dengan hak pembuat fungsi untuk melewati RLS secara terkontrol:
-- hanya mengembalikan kolom sesi, mengunci search_path, dan dicabut dari role public/anon.
create or replace function public.sesi_terisi(p_dosen_id bigint, p_tanggal date)
returns table (sesi text)
language sql
stable
security definer
set search_path = public
as $$
  select b.sesi
  from public.booking b
  where b.dosen_id = p_dosen_id
    and b.tanggal = p_tanggal
    and b.status <> 'batal';
$$;

revoke all on function public.sesi_terisi(bigint, date) from public, anon;
grant execute on function public.sesi_terisi(bigint, date) to authenticated;

-- 7. Realtime publication untuk sinkronisasi perubahan status booking secara langsung
-- REPLICA IDENTITY FULL memastikan filter user_id tetap bekerja lengkap saat UPDATE maupun DELETE.
alter table public.booking replica identity full;
alter publication supabase_realtime add table public.booking;
