-- Warna jendela sekolah dipilih super admin. Jalankan SETELAH peran-admin.sql (aman diulang).
create table if not exists public.lpj_pengaturan(kunci text primary key, nilai text not null);
alter table public.lpj_pengaturan enable row level security;
drop policy if exists lpj_pengaturan_baca on public.lpj_pengaturan;
create policy lpj_pengaturan_baca on public.lpj_pengaturan for select to authenticated using (true);
drop policy if exists lpj_pengaturan_tulis on public.lpj_pengaturan;
create policy lpj_pengaturan_tulis on public.lpj_pengaturan for all to authenticated
 using (exists(select 1 from public.lpj_admin a where a.user_id=auth.uid() and a.super))
 with check (exists(select 1 from public.lpj_admin a where a.user_id=auth.uid() and a.super));
grant select, insert, update on public.lpj_pengaturan to authenticated;
notify pgrst, 'reload schema';
