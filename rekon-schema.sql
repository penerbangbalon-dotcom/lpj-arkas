-- Rekon BOSP. Jalankan di Supabase > SQL Editor (aman diulang).
create table if not exists public.lpj_admin(user_id uuid primary key references auth.users(id) on delete cascade);
alter table public.lpj_admin enable row level security;
drop policy if exists lpj_admin_self on public.lpj_admin;
create policy lpj_admin_self on public.lpj_admin for select to authenticated using (user_id=auth.uid());
create table if not exists public.lpj_rekon(
 npsn text not null, periode text not null, urut int not null, tx jsonb not null,
 rk numeric, fisik numeric, primary key(npsn,periode));
alter table public.lpj_rekon enable row level security;
drop policy if exists lpj_rekon_sekolah on public.lpj_rekon;
create policy lpj_rekon_sekolah on public.lpj_rekon for all to authenticated
 using (lower(auth.jwt()->>'email')='npsn-'||lower(npsn)||'@lpjarkas.sch.id')
 with check (lower(auth.jwt()->>'email')='npsn-'||lower(npsn)||'@lpjarkas.sch.id');
drop policy if exists lpj_rekon_admin on public.lpj_rekon;
create policy lpj_rekon_admin on public.lpj_rekon for select to authenticated
 using (exists(select 1 from public.lpj_admin a where a.user_id=auth.uid()));
grant select on public.lpj_admin to authenticated;
grant select, insert, update on public.lpj_rekon to authenticated;
create or replace function public.lpj_reset_sandi(p_npsn text) returns boolean
language plpgsql security definer set search_path='' as $$
begin
 if not exists(select 1 from public.lpj_admin where user_id=auth.uid()) then raise exception 'Khusus admin'; end if;
 update auth.users set encrypted_password=extensions.crypt(p_npsn, extensions.gen_salt('bf')), updated_at=now()
 where email='npsn-'||lower(p_npsn)||'@lpjarkas.sch.id';
 return found;
end $$;
revoke all on function public.lpj_reset_sandi(text) from public, anon;
grant execute on function public.lpj_reset_sandi(text) to authenticated;
-- ADMIN: buat user di Authentication > Users > Add user (Auto Confirm), lalu jalankan:
-- insert into public.lpj_admin select id from auth.users where email='EMAIL-ADMIN-ANDA';

alter table public.lpj_rekon add column if not exists berkas jsonb not null default '[]';
insert into storage.buckets(id,name,public,file_size_limit) values('lpj-bukti','lpj-bukti',false,5242880) on conflict (id) do nothing;
drop policy if exists lpj_bukti_sekolah on storage.objects;
create policy lpj_bukti_sekolah on storage.objects for all to authenticated
 using (bucket_id='lpj-bukti' and lower(auth.jwt()->>'email')='npsn-'||(storage.foldername(name))[1]||'@lpjarkas.sch.id')
 with check (bucket_id='lpj-bukti' and lower(auth.jwt()->>'email')='npsn-'||(storage.foldername(name))[1]||'@lpjarkas.sch.id');
drop policy if exists lpj_bukti_admin on storage.objects;
create policy lpj_bukti_admin on storage.objects for select to authenticated
 using (bucket_id='lpj-bukti' and exists(select 1 from public.lpj_admin a where a.user_id=auth.uid()));
