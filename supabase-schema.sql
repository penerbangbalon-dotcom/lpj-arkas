-- LPJ ARKAS: skema Supabase (awalan lpj_ agar tidak bentrok dengan aplikasi lain di proyek yang sama)
create table if not exists public.lpj_schools(
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  cfg jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now());
create table if not exists public.lpj_bku(
  school_id uuid primary key references public.lpj_schools(id) on delete cascade,
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  tx jsonb not null default '[]'::jsonb,
  kg jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now());
create table if not exists public.lpj_rkas(
  school_id uuid primary key references public.lpj_schools(id) on delete cascade,
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now());
create index if not exists lpj_schools_user on public.lpj_schools(user_id);
create index if not exists lpj_bku_user on public.lpj_bku(user_id);
create index if not exists lpj_rkas_user on public.lpj_rkas(user_id);
alter table public.lpj_schools enable row level security;
alter table public.lpj_bku enable row level security;
alter table public.lpj_rkas enable row level security;
drop policy if exists lpj_schools_own on public.lpj_schools;
create policy lpj_schools_own on public.lpj_schools for all to authenticated using (user_id=(select auth.uid())) with check (user_id=(select auth.uid()));
drop policy if exists lpj_bku_own on public.lpj_bku;
create policy lpj_bku_own on public.lpj_bku for all to authenticated using (user_id=(select auth.uid())) with check (user_id=(select auth.uid()));
drop policy if exists lpj_rkas_own on public.lpj_rkas;
create policy lpj_rkas_own on public.lpj_rkas for all to authenticated using (user_id=(select auth.uid())) with check (user_id=(select auth.uid()));
grant select, insert, update, delete on public.lpj_schools, public.lpj_bku, public.lpj_rkas to authenticated;
