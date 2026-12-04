# Panduan Login (NPSN + kata sandi)

## Untuk admin: sekali saja, di dashboard Supabase
1. Pastikan proyek aktif (tidak berstatus *Paused*).
2. **Authentication > Sign In / Providers**: nyalakan **Allow new users to sign up** dan provider **Email**,
   lalu **matikan Confirm email** dan simpan. Wajib, tanpa ini sekolah tidak bisa masuk.
3. **SQL Editor**: tempel seluruh isi `supabase-schema.sql`, lalu Run. Aman dijalankan ulang.
4. Jika pernah mendaftar dengan NPSN yang sama saat Confirm email masih menyala,
   hapus akun itu di **Authentication > Users**.
5. Unggah `index.html` yang baru ke hosting (Vercel).

## Untuk sekolah
1. Buka alamat aplikasi.
2. Pertama kali: isi NPSN dan kata sandi, tekan **Daftar sekolah baru**.
3. Berikutnya: isi NPSN dan kata sandi, tekan **Masuk**.
4. Di komputer bersama, tekan **Keluar** setelah selesai.

## Hal yang perlu diketahui admin
- **Lupa kata sandi:** tidak ada email pemulihan. Gunakan `reset-sandi.sql`.
- **NPSN bersifat publik:** siapa pun bisa mendaftarkan NPSN yang belum terdaftar. Jika ada sekolah yang
  NPSN-nya sudah dipakai orang lain, verifikasi dulu, lalu hapus akun itu di Authentication > Users
  (data akun tersebut ikut terhapus). Untuk pemakaian luas, pertimbangkan persetujuan admin.
- **Satu akun per NPSN:** kepala sekolah dan bendahara memakai akun yang sama.
- Alamat `npsn-...@lpjarkas.sch.id` hanya penanda internal, bukan kotak surat.
