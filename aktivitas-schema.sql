-- Catatan aktivitas operator. Jalankan SETELAH rekon-schema.sql di Supabase > SQL Editor (aman diulang).
create table if not exists public.lpj_aktivitas(
 id bigint generated always as identity primary key, npsn text not null, periode text not null,
 apa text not null, waktu timestamptz not null default now());
alter table public.lpj_aktivitas enable row level security;
drop policy if exists lpj_aktivitas_admin on public.lpj_aktivitas;
create policy lpj_aktivitas_admin on public.lpj_aktivitas for select to authenticated
 using (exists(select 1 from public.lpj_admin a where a.user_id=auth.uid()));
grant select on public.lpj_aktivitas to authenticated;

create or replace function public.lpj_catat_aktivitas() returns trigger
language plpgsql security definer set search_path='' as $$
declare apa text[]:='{}'; baru int; lama int;
begin
 if coalesce(auth.jwt()->>'email','') not like 'npsn-%' then return new; end if;
 if tg_op='INSERT' then apa:=array['Mengunggah BKU'];
 else
  if new.tx is distinct from old.tx then apa:=apa||'Memperbarui BKU'::text; end if;
  if new.rk is distinct from old.rk or new.fisik is distinct from old.fisik then apa:=apa||'Menyimpan saldo'::text; end if;
  if new.berkas is distinct from old.berkas then
   baru:=jsonb_array_length(new.berkas); lama:=jsonb_array_length(old.berkas);
   apa:=apa||(case when baru>lama then 'Mengunggah berkas' when baru<lama then 'Menghapus berkas' else 'Memperbarui berkas' end)::text;
  end if;
 end if;
 if cardinality(apa)>0 then
  insert into public.lpj_aktivitas(npsn,periode,apa) values(new.npsn,new.periode,array_to_string(apa,', '));
 end if;
 return new;
end $$;
drop trigger if exists lpj_rekon_aktivitas on public.lpj_rekon;
create trigger lpj_rekon_aktivitas after insert or update on public.lpj_rekon
 for each row execute function public.lpj_catat_aktivitas();
