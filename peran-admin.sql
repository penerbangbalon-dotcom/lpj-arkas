-- Peran super admin. Jalankan SETELAH pengguna-schema.sql di Supabase > SQL Editor (aman diulang).
-- Jika pengguna-schema.sql dijalankan lagi, jalankan file ini sekali lagi.
alter table public.lpj_admin add column if not exists super boolean not null default false;
do $$ begin
 if not exists(select 1 from auth.users where lower(email)='penerbangbalon@gmail.com') then
  raise exception 'Akun penerbangbalon@gmail.com belum ada. Buat dulu di Authentication > Users.'; end if;
end $$;
insert into public.lpj_admin(user_id,super) select id,true from auth.users where lower(email)='penerbangbalon@gmail.com'
on conflict(user_id) do update set super=true;

create or replace function public.lpj_user_aksi(p_id uuid, p_aksi text, p_sandi text default null)
returns void language plpgsql security definer set search_path='' as $$
declare sup boolean; sasaran_admin boolean;
begin
 perform public.lpj_wajib_admin();
 select a.super into sup from public.lpj_admin a where a.user_id=auth.uid();
 sasaran_admin := exists(select 1 from public.lpj_admin a where a.user_id=p_id);
 if not exists(select 1 from auth.users u where u.id=p_id and (u.email like '%@lpjarkas.sch.id' or sasaran_admin)) then raise exception 'Bukan akun LPJ'; end if;
 if (p_aksi in ('jadiadmin','cabutadmin') or sasaran_admin or exists(select 1 from auth.users u where u.id=p_id and u.email like 'adm-%')) and not sup and p_id<>auth.uid()
  then raise exception 'Hanya super admin yang bisa mengelola akun admin'; end if;
 if p_aksi in ('jadiadmin','cabutadmin') and not sup then raise exception 'Hanya super admin'; end if;
 if p_id=auth.uid() and p_aksi in ('nonaktif','cabutadmin','hapus') then raise exception 'Tidak bisa untuk akun sendiri'; end if;
 if p_aksi='sandi' then
  if length(coalesce(p_sandi,''))<8 then raise exception 'Sandi minimal 8 karakter'; end if;
  update auth.users set encrypted_password=extensions.crypt(p_sandi,extensions.gen_salt('bf')),updated_at=now() where id=p_id;
 elsif p_aksi='nonaktif' then
  update auth.users set banned_until=now()+interval '100 years' where id=p_id;
  delete from auth.sessions where user_id=p_id;
 elsif p_aksi='aktif' then update auth.users set banned_until=null where id=p_id;
 elsif p_aksi='jadiadmin' then insert into public.lpj_admin(user_id) values(p_id) on conflict do nothing;
 elsif p_aksi='cabutadmin' then delete from public.lpj_admin where user_id=p_id;
 elsif p_aksi='hapus' then delete from auth.users where id=p_id;
 else raise exception 'Aksi tidak dikenal';
 end if;
end $$;
