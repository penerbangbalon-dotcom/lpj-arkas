-- Manajemen pengguna LPJ ARKAS. Jalankan SETELAH rekon-schema.sql di Supabase > SQL Editor (aman diulang).
-- Hanya akun LPJ (@lpjarkas.sch.id) dan admin yang bisa dilihat/diubah; akun aplikasi lain di proyek ini tidak disentuh.
create or replace function public.lpj_wajib_admin() returns void language plpgsql security definer set search_path='' as $$
begin if not exists(select 1 from public.lpj_admin where user_id=auth.uid()) then raise exception 'Khusus admin'; end if; end $$;

create or replace function public.lpj_user_list()
returns table(id uuid,email text,admin boolean,aktif boolean,dibuat timestamptz,masuk timestamptz)
language plpgsql security definer set search_path='' as $$
begin
 perform public.lpj_wajib_admin();
 return query select u.id, u.email::text, a.user_id is not null, coalesce(u.banned_until<now(),true), u.created_at, u.last_sign_in_at
 from auth.users u left join public.lpj_admin a on a.user_id=u.id
 where u.email like '%@lpjarkas.sch.id' or a.user_id is not null order by u.email;
end $$;

-- p_aksi: sandi | aktif | nonaktif | jadiadmin | cabutadmin | hapus
create or replace function public.lpj_user_aksi(p_id uuid, p_aksi text, p_sandi text default null)
returns void language plpgsql security definer set search_path='' as $$
begin
 perform public.lpj_wajib_admin();
 if not exists(select 1 from auth.users u where u.id=p_id and (u.email like '%@lpjarkas.sch.id'
    or exists(select 1 from public.lpj_admin a where a.user_id=u.id))) then raise exception 'Bukan akun LPJ'; end if;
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
revoke all on function public.lpj_wajib_admin() from public, anon;
revoke all on function public.lpj_user_list() from public, anon;
revoke all on function public.lpj_user_aksi(uuid,text,text) from public, anon;
grant execute on function public.lpj_user_list() to authenticated;
grant execute on function public.lpj_user_aksi(uuid,text,text) to authenticated;
