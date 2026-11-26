# Penjelasan schema.sql (Langkah 02)

| Baris | Maksud |
|---|---|
| `begin;` | Memulai transaksi. Semua perintah di bawah dijalankan sebagai satu kesatuan; jika satu gagal, semuanya dibatalkan. |
| `create table public.catatan (` | Membuat tabel `catatan` di skema `public` (skema yang diekspos Data API). |
| `id bigint generated always as identity primary key,` | Kolom `id` bertipe bilangan bulat besar, dibuat otomatis oleh database (auto increment) dan menjadi primary key. Klien tidak bisa mengisinya sendiri. |
| `user_id uuid not null default auth.uid()` | Kolom pemilik catatan bertipe UUID, wajib ada, dan nilai default-nya diambil dari ID pengguna yang sedang login (`auth.uid()`). |
| `references auth.users(id) on delete cascade,` | Foreign key ke tabel `auth.users`. Jika akun dihapus, semua catatannya ikut terhapus. |
| `judul text not null` | Kolom judul bertipe teks dan wajib diisi. |
| `check (char_length(btrim(judul)) between 1 and 100),` | Validasi: setelah spasi di awal/akhir dibuang, panjang judul harus 1–100 karakter. |
| `isi text not null` | Kolom isi catatan bertipe teks dan wajib diisi. |
| `check (char_length(btrim(isi)) between 1 and 2000),` | Validasi: panjang isi (tanpa spasi tepi) 1–2000 karakter. |
| `tanggal date not null,` | Tanggal catatan (tanpa jam), wajib diisi. |
| `created_at timestamptz not null default now()` | Waktu pembuatan baris lengkap dengan zona waktu, terisi otomatis dengan waktu sekarang. |
| `);` | Menutup definisi tabel. |
| `create index catatan_user_id_idx on public.catatan (user_id);` | Membuat index pada `user_id` agar pencarian catatan per pengguna (yang dilakukan policy RLS) lebih cepat. |
| `alter table public.catatan enable row level security;` | Mengaktifkan Row Level Security. Setelah ini, tidak ada baris yang bisa diakses kecuali diizinkan oleh policy. |
| `revoke all on public.catatan from public, anon, authenticated;` | Mencabut semua hak akses bawaan dari semua peran, termasuk pengunjung tanpa login (`anon`) dan pengguna login (`authenticated`). Mulai dari nol. |
| `grant select, delete on public.catatan to authenticated;` | Memberi pengguna yang login hak membaca (SELECT) dan menghapus (DELETE) pada tabel. |
| `grant insert (judul, isi, tanggal), update (judul, isi)` | Memberi hak INSERT hanya untuk kolom `judul`, `isi`, `tanggal`, dan UPDATE hanya untuk `judul`, `isi`. Kolom `id`, `user_id`, `created_at` tidak bisa diisi/diubah klien. |
| `on public.catatan to authenticated;` | Lanjutan baris sebelumnya: hak tersebut berlaku pada tabel `catatan` untuk peran `authenticated`. |
| `create policy catatan_baca on public.catatan` | Membuat policy bernama `catatan_baca` pada tabel `catatan`. |
| `for select to authenticated` | Policy ini berlaku untuk operasi SELECT oleh pengguna login. |
| `using ((select auth.uid()) = user_id);` | Hanya baris yang `user_id`-nya sama dengan ID pengguna login yang terlihat. `(select auth.uid())` ditulis dalam subquery agar dihitung sekali per query (lebih cepat). |
| `create policy catatan_tambah on public.catatan` | Membuat policy `catatan_tambah`. |
| `for insert to authenticated` | Berlaku untuk INSERT oleh pengguna login. |
| `with check ((select auth.uid()) = user_id);` | Baris baru hanya diterima jika `user_id`-nya sama dengan ID pengguna login, sehingga tidak bisa membuat catatan atas nama orang lain. |
| `create policy catatan_ubah on public.catatan` | Membuat policy `catatan_ubah`. |
| `for update to authenticated` | Berlaku untuk UPDATE oleh pengguna login. |
| `using ((select auth.uid()) = user_id)` | Baris yang boleh dipilih untuk diubah hanya milik pengguna sendiri. |
| `with check ((select auth.uid()) = user_id);` | Hasil setelah diubah juga harus tetap milik pengguna sendiri. |
| `create policy catatan_hapus on public.catatan` | Membuat policy `catatan_hapus`. |
| `for delete to authenticated` | Berlaku untuk DELETE oleh pengguna login. |
| `using ((select auth.uid()) = user_id);` | Hanya catatan milik sendiri yang bisa dihapus. |
| `commit;` | Menyimpan permanen seluruh perubahan dalam transaksi. |

## Peran USING dan WITH CHECK

`USING` adalah syarat yang diperiksa pada baris yang **sudah ada** di tabel: ia menentukan baris mana yang boleh dilihat (SELECT), dipilih untuk diubah (UPDATE), atau dihapus (DELETE). Baris yang tidak memenuhi `USING` dianggap tidak ada bagi pengguna tersebut, sehingga ketika akun B mencoba mengubah atau menghapus catatan milik akun A, query tidak menemukan baris apa pun dan aplikasi menampilkan "Catatan tidak dapat diubah/dihapus". `WITH CHECK` adalah syarat yang diperiksa pada data **baru atau hasil perubahan** sebelum disimpan (INSERT dan UPDATE): jika baris hasilnya tidak memenuhi syarat, database menolak perintah dengan error. Pada DailyNote, keduanya memakai syarat yang sama, `auth.uid() = user_id`, sehingga pengguna hanya bisa membaca, menghapus, dan mengubah catatannya sendiri, dan tidak bisa membuat atau memindahkan catatan menjadi milik akun lain.
