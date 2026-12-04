-- Atur ulang kata sandi sekolah. Jalankan di Supabase > SQL Editor (hanya admin).
-- Ganti 20201234 dengan NPSN sekolah (huruf ditulis kecil) dan SandiBaru123 dengan kata sandi baru.
update auth.users
set encrypted_password = extensions.crypt('SandiBaru123', extensions.gen_salt('bf')), updated_at = now()
where email = 'npsn-20201234@lpjarkas.sch.id';
-- Hasil harus "1 row". Jika 0, NPSN tersebut belum terdaftar.
