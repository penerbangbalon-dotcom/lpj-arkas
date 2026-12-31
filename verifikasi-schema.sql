-- Verifikasi & hapus berkas oleh admin. Jalankan SETELAH rekon-schema.sql, di Supabase > SQL Editor (aman diulang).
create table if not exists public.lpj_verif(
 npsn text not null, periode text not null,
 status text not null check (status in ('ok','revisi')),
 catatan text not null default '', sidik text not null,
 waktu timestamptz not null default now(), primary key(npsn,periode));
alter table public.lpj_verif enable row level security;
drop policy if exists lpj_verif_admin on public.lpj_verif;
create policy lpj_verif_admin on public.lpj_verif for all to authenticated
 using (exists(select 1 from public.lpj_admin a where a.user_id=auth.uid()))
 with check (exists(select 1 from public.lpj_admin a where a.user_id=auth.uid()));
drop policy if exists lpj_verif_sekolah on public.lpj_verif;
create policy lpj_verif_sekolah on public.lpj_verif for select to authenticated
 using (lower(auth.jwt()->>'email')='npsn-'||lower(npsn)||'@lpjarkas.sch.id');
grant select, insert, update, delete on public.lpj_verif to authenticated;

drop policy if exists lpj_bukti_admin_hapus on storage.objects;
create policy lpj_bukti_admin_hapus on storage.objects for delete to authenticated
 using (bucket_id='lpj-bukti' and exists(select 1 from public.lpj_admin a where a.user_id=auth.uid()));

-- p_urut null = semua bulan. p_data true = angka rekon ikut dihapus.
create or replace function public.lpj_hapus_rekon(p_npsn text, p_urut int, p_data boolean) returns void
language plpgsql security definer set search_path='' as $$
begin
 if not exists(select 1 from public.lpj_admin where user_id=auth.uid()) then raise exception 'Khusus admin'; end if;
 delete from public.lpj_verif v using public.lpj_rekon r
  where r.npsn=p_npsn and (p_urut is null or r.urut=p_urut) and v.npsn=r.npsn and v.periode=r.periode;
 if p_data then delete from public.lpj_rekon where npsn=p_npsn and (p_urut is null or urut=p_urut);
 else update public.lpj_rekon set berkas='[]' where npsn=p_npsn and (p_urut is null or urut=p_urut);
 end if;
end $$;
revoke all on function public.lpj_hapus_rekon(text,int,boolean) from public, anon;
grant execute on function public.lpj_hapus_rekon(text,int,boolean) to authenticated;
