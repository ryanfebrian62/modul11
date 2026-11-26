# Hasil Uji DailyNote (26 November 2026)

Pengujian dilakukan melalui Data API Supabase dengan sesi login masing-masing akun (publishable key + JWT pengguna), bukan dengan peran administratif.

- Akun A: `ryan@gmail.com`
- Akun B: `feb@example.com`

## Uji CRUD (akun A)

| Uji | Hasil |
|---|---|
| Login | Berhasil, sesi diterbitkan |
| INSERT "Uji API A" | Tersimpan (id 1, tanggal 2026-11-26), `user_id` terisi otomatis |
| SELECT | Catatan tampil |
| UPDATE judul | Berhasil menjadi "Uji API A (diubah)" |
| UPDATE kolom `user_id` | Ditolak: `permission denied for table catatan` (GRANT hanya untuk judul dan isi) |
| DELETE | Berhasil, daftar kembali kosong |

## Uji isolasi dua akun (RLS)

| Uji | Hasil | Keterangan |
|---|---|---|
| A membuat "Rahasia A" | id 2 | |
| B membuat "Rahasia B" | id 3 | |
| A melihat daftar | hanya "Rahasia A" | policy `catatan_baca` |
| B melihat daftar | hanya "Rahasia B" | policy `catatan_baca` |
| B membaca id 2 (milik A) | `[]` (tidak ada baris) | baris A tidak terlihat oleh B |
| B mengubah id 2 | `[]` (0 baris diubah) | policy `catatan_ubah` USING; di aplikasi muncul "Catatan tidak dapat diubah." |
| B menghapus id 2 | `[]` (0 baris dihapus) | policy `catatan_hapus` USING; di aplikasi muncul "Catatan tidak dapat dihapus." |
| A memeriksa ulang id 2 | "Rahasia A" masih utuh | data A aman |

Kesimpulan: RLS berhasil mengisolasi data. Setiap akun hanya dapat membaca, mengubah, dan menghapus catatannya sendiri, dan tidak dapat mengubah pemilik catatan.
