begin;

create table public.catatan (
  id bigint generated always as identity primary key,
  user_id uuid not null default auth.uid()
    references auth.users(id) on delete cascade,
  judul text not null
    check (char_length(btrim(judul)) between 1 and 100),
  isi text not null
    check (char_length(btrim(isi)) between 1 and 2000),
  tanggal date not null,
  created_at timestamptz not null default now()
);

create index catatan_user_id_idx on public.catatan (user_id);

alter table public.catatan enable row level security;
revoke all on public.catatan from public, anon, authenticated;
grant select, delete on public.catatan to authenticated;
grant insert (judul, isi, tanggal), update (judul, isi)
  on public.catatan to authenticated;

create policy catatan_baca on public.catatan
  for select to authenticated
  using ((select auth.uid()) = user_id);

create policy catatan_tambah on public.catatan
  for insert to authenticated
  with check ((select auth.uid()) = user_id);

create policy catatan_ubah on public.catatan
  for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy catatan_hapus on public.catatan
  for delete to authenticated
  using ((select auth.uid()) = user_id);

commit;
