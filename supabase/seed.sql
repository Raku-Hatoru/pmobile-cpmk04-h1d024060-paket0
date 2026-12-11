-- ============================================================================
-- Data Contoh (Seed): Booking Konsultasi Dosen (CPMK 04 - Paket 10)
-- Catatan: Daftarkan minimal satu akun lewat aplikasi terlebih dahulu sebelum
-- menjalankan seed booking agar auth.users sudah terisi.
-- ============================================================================

-- 1. Seed data dosen (minimal 5 dosen; aman dijalankan ulang)
insert into public.dosen (nama, kode, bidang)
values
  ('Dr. Ahmad Fauzi, M.Kom.', 'DSN01', 'Rekayasa Perangkat Lunak'),
  ('Ir. Ratna Sari, M.T.', 'DSN02', 'Kecerdasan Buatan'),
  ('Budi Santoso, S.Kom., M.Cs.', 'DSN03', 'Jaringan & Keamanan Siber'),
  ('Dr. Dewi Lestari, M.Sc.', 'DSN04', 'Basis Data & Data Science'),
  ('Rizky Pratama, S.T., M.Kom.', 'DSN05', 'Pemrograman Mobile & Web'),
  ('Hendra Wijaya, S.Kom., M.Kom.', 'DSN06', 'Sistem Informasi & UI/UX')
on conflict (kode) do nothing;

-- 2. Matikan sementara trigger tanggal agar data riwayat di masa lalu bisa dimasukkan
alter table public.booking disable trigger trg_booking_validate;

do $$
declare
  v_user_id uuid;
  v_today   date := (now() at time zone 'Asia/Jakarta')::date;
  -- date_trunc('week', ...) selalu menghasilkan hari Senin (isodow = 1),
  -- sehingga semua offset di bawah dijamin jatuh pada hari kerja (Senin-Jumat).
  v_monday  date := date_trunc('week', v_today)::date;
  v_d1      bigint;
  v_d2      bigint;
  v_d3      bigint;
  v_d4      bigint;
  v_d5      bigint;
  v_d6      bigint;
begin
  select id
    into v_user_id
    from auth.users
   order by created_at asc
   limit 1;

  if v_user_id is null then
    raise notice 'Belum ada user di auth.users. Daftarkan satu akun terlebih dahulu sebelum menjalankan seed booking.';
    return;
  end if;

  if exists (select 1 from public.booking where user_id = v_user_id) then
    raise notice 'Data booking contoh untuk user pertama sudah ada, bagian seed booking dilewati.';
    return;
  end if;

  select id into v_d1 from public.dosen where kode = 'DSN01';
  select id into v_d2 from public.dosen where kode = 'DSN02';
  select id into v_d3 from public.dosen where kode = 'DSN03';
  select id into v_d4 from public.dosen where kode = 'DSN04';
  select id into v_d5 from public.dosen where kode = 'DSN05';
  select id into v_d6 from public.dosen where kode = 'DSN06';

  -- 12 baris booking: campuran tanggal lewat & akan datang, hari kerja, dan 4 status
  insert into public.booking (user_id, dosen_id, tanggal, sesi, topik, status)
  values
    -- Tanggal lewat (riwayat)
    (v_user_id, v_d1, v_monday - 14, '08.00', 'Bimbingan topik proposal skripsi', 'selesai'),
    (v_user_id, v_d2, v_monday - 12, '10.00', 'Konsultasi arsitektur model AI', 'selesai'),
    (v_user_id, v_d3, v_monday - 10, '13.00', 'Review rancangan topologi jaringan', 'batal'),
    (v_user_id, v_d4, v_monday - 7,  '15.00', 'Diskusi normalisasi skema database', 'selesai'),
    (v_user_id, v_d5, v_monday - 5,  '08.00', 'Asistensi tugas besar Flutter GetX', 'selesai'),
    (v_user_id, v_d6, v_monday - 3,  '10.00', 'Evaluasi wireframe aplikasi kampus', 'batal'),

    -- Tanggal akan datang (mendatang & riwayat batal)
    (v_user_id, v_d1, v_monday + 7,  '08.00', 'Konsultasi revisi bab 1 skripsi', 'dikonfirmasi'),
    (v_user_id, v_d2, v_monday + 8,  '10.00', 'Diskusi dataset pelatihan klasifikasi', 'menunggu'),
    (v_user_id, v_d4, v_monday + 9,  '13.00', 'Review implementasi RLS Supabase', 'dikonfirmasi'),
    (v_user_id, v_d5, v_monday + 10, '15.00', 'Bimbingan integrasi state GetX', 'menunggu'),
    (v_user_id, v_d3, v_monday + 11, '08.00', 'Konsultasi keamanan autentikasi JWT', 'batal'),
    (v_user_id, v_d6, v_monday + 14, '10.00', 'Diskusi hasil uji usability prototipe', 'menunggu');

  raise notice 'Seed berhasil: 12 baris booking contoh ditambahkan untuk user %.', v_user_id;
end $$;

-- 3. Nyalakan kembali trigger validasi tanggal
alter table public.booking enable trigger trg_booking_validate;
