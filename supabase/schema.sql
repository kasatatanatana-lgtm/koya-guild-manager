-- Supabase SQL Editor で一度だけ実行してください。
create extension if not exists pgcrypto;

create table if not exists public.guild_admins (
  user_id uuid primary key references auth.users(id) on delete cascade
);

create or replace function public.is_guild_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.guild_admins
    where user_id = (select auth.uid())
  );
$$;

revoke all on function public.is_guild_admin() from public;
grant execute on function public.is_guild_admin() to authenticated;

create table if not exists public.members (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  gender text not null default '未設定' check (gender in ('未設定','男性','女性')),
  role text not null default '',
  is_lord boolean not null default false,
  is_hall boolean not null default false,
  available_times text[] not null default '{}',
  created_at timestamptz not null default now()
);

create table if not exists public.teams (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  start_time text not null,
  capacity integer not null check (capacity between 1 and 50),
  required_lords integer not null default 0 check (required_lords >= 0),
  required_halls integer not null default 0 check (required_halls >= 0),
  required_women integer not null default 0 check (required_women >= 0),
  created_at timestamptz not null default now()
);

create table if not exists public.team_members (
  team_id uuid not null references public.teams(id) on delete cascade,
  member_id uuid not null unique references public.members(id) on delete cascade,
  assigned_at timestamptz not null default now(),
  primary key (team_id, member_id)
);

alter table public.guild_admins enable row level security;
alter table public.members enable row level security;
alter table public.teams enable row level security;
alter table public.team_members enable row level security;

-- All authenticated guild accounts can view the roster and teams.
create policy "authenticated can read members" on public.members
for select to authenticated using (true);
create policy "authenticated can read teams" on public.teams
for select to authenticated using (true);
create policy "authenticated can read assignments" on public.team_members
for select to authenticated using (true);

-- Only users explicitly listed in guild_admins can change the roster/teams.
create policy "admins manage members" on public.members
for all to authenticated using (public.is_guild_admin())
with check (public.is_guild_admin());
create policy "admins manage teams" on public.teams
for all to authenticated using (public.is_guild_admin())
with check (public.is_guild_admin());
create policy "admins manage assignments" on public.team_members
for all to authenticated using (public.is_guild_admin())
with check (public.is_guild_admin());

-- Users can only see their own admin membership row.
create policy "users read own admin status" on public.guild_admins
for select to authenticated using (user_id = (select auth.uid()));

grant usage on schema public to authenticated;
grant select, insert, update, delete on public.members, public.teams, public.team_members to authenticated;
grant select on public.guild_admins to authenticated;

-- Add the admin account after creating it in Authentication > Users:
-- insert into public.guild_admins(user_id)
-- select id from auth.users where email = 'ADMIN_EMAIL_HERE';
