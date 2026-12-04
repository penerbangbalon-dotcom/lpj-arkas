# Pembuat LPJ ARKAS

Aplikasi web satu halaman untuk membuat kuitansi, SPPD, daftar honor, daftar hadir,
berita acara, dan SPTB dari BKU ARKAS (PDF, Excel, CSV, atau teks).

- Berjalan sepenuhnya di peramban. Tidak ada server dan tidak ada database.
- Data tersimpan di localStorage peramban pengguna. Gunakan tombol **Simpan cadangan**
  untuk memindahkan data antar perangkat.
- Kuitansi tanpa kop surat, ukuran 21 x 9,9 cm (3 per halaman A4) atau 2 per halaman A4.

## Kertas Kerja RKAS
Menu **Kertas Kerja** menyusun RKAS format ARKAS (kolom, semester, dan bulan sama dengan template),
memberi saran kode kegiatan dan rekening belanja, dan mengunduh .xlsx berumus.
Dasar: Permendikdasmen No. 8 Tahun 2026 dan kode referensi ARKAS 4 (BOS) 2026.
Kontrol otomatis: buku minimal 10% pagu, honor maksimal 20% (negeri) atau 40% (swasta),
pemeliharaan prasarana maksimal 20%, uraian maksimal 500 karakter. Tombol **Generate**
membuat draf dari pagu; **Impor Excel RKAS** membaca file berformat sama dengan contoh.
Kode referensi dapat berubah di ARKAS 4: cocokkan sebelum mengunggah.

## Menjalankan
Buka `index.html` di peramban, atau pasang di hosting statis (Vercel, GitHub Pages, Netlify).

## Catatan
Format dokumen dapat berbeda antar daerah. Periksa hasil cetak sebelum dipakai sebagai bukti LPJ.

## Versi Supabase
- Jalankan `supabase-schema.sql` di proyek Supabase, lalu isi `LPJ_SUPA.url` dan `LPJ_SUPA.key` (anon/publishable key) di bagian skrip terakhir `index.html`.
- Masuk dengan NPSN dan kata sandi (lihat PANDUAN-LOGIN.md): data BKU, sekolah, dan kertas kerja tersimpan per akun (RLS aktif). Tanpa konfigurasi, aplikasi tetap jalan lokal.
- Banyak sekolah: BKU dan Kertas Kerja memilih sekolah masing-masing.
- Kertas Kerja: kontrol juknis berkelompok (batas anggaran, honor, belanja modal, larangan, kelengkapan komponen), 8 standar, belanja modal (5.2.xx), paket cepat (O2SN, FLS2N, majalah, buku administrasi kelas), dan pencarian kode kegiatan.

## Pembaruan (Des 2026)
- Perbaikan: tombol Baca teks tempelan kembali berfungsi; salah ketik "Lumpsum" di SPPD; total daftar honor kini dari jumlah per orang.
- Setelah impor BKU muncul ringkasan (jumlah bukti, total, per bulan) untuk dicocokkan dengan total BKU.
- Transaksi: kolom Pajak (PPh 21, PPN, PPh 22) tampil di kuitansi; PPh 21 tampil di daftar honor. Tulisan merah di kolom No. bukti memberi peringatan data belum lengkap.
- Nomor otomatis Berita Acara, SPTB, dan tanda terima honor (format diatur di Data sekolah).
- Dashboard: rekap per bulan, per rekening, realisasi terhadap Kertas Kerja, dan unduh rekap Excel.
- File cadangan .json disaring saat dibuka.
- Pratinjau dokumen bisa diedit langsung (ubah teks, hapus paragraf, baris tabel, atau halaman, tambah baris); Cetak mencetak hasil edit. Tombol Unduh Word (.doc) menghasilkan file yang bisa disunting di Word atau LibreOffice (tata letak lebih sederhana daripada hasil cetak).
