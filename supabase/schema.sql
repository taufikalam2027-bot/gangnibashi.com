-- Gangni Bashi: Supabase database setup
-- Run this entire file once in Supabase Dashboard -> SQL Editor -> New query.

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  name text not null,
  profession text not null,
  blood_group text,
  requested_role text not null check (requested_role in ('সদস্য', 'পরিচালক', 'সভাপতি')),
  status text not null default 'pending' check (status in ('pending', 'approved', 'rejected')),
  approved_role text check (approved_role in ('সদস্য', 'পরিচালক', 'সভাপতি')),
  rules_accepted boolean not null default false,
  created_at timestamptz not null default now()
);

-- Private application data: a signed-in user can read only their own row.
alter table public.profiles enable row level security;
drop policy if exists "Users can read their own profile" on public.profiles;
create policy "Users can read their own profile"
  on public.profiles for select
  to authenticated
  using ((select auth.uid()) = id);

-- Create a private profile automatically when an account is created.
-- The browser never receives permission to insert or approve profile rows.
create or replace function public.create_profile_for_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (
    id, name, profession, blood_group, requested_role, status, rules_accepted
  ) values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'name', 'নাম দেওয়া হয়নি'),
    coalesce(new.raw_user_meta_data ->> 'profession', 'উল্লেখ করা হয়নি'),
    nullif(new.raw_user_meta_data ->> 'blood_group', ''),
    coalesce(new.raw_user_meta_data ->> 'requested_role', 'সদস্য'),
    'pending',
    coalesce((new.raw_user_meta_data ->> 'rules_accepted')::boolean, false)
  );
  return new;
end;
$$;

drop trigger if exists on_auth_user_created_create_profile on auth.users;
create trigger on_auth_user_created_create_profile
  after insert on auth.users
  for each row execute procedure public.create_profile_for_new_user();

-- Only approved, intentionally public fields are stored here.
create table if not exists public.public_members (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  approved_role text not null check (approved_role in ('সদস্য', 'পরিচালক', 'সভাপতি')),
  created_at timestamptz not null default now()
);

alter table public.public_members enable row level security;
drop policy if exists "Anyone can view public members" on public.public_members;
create policy "Anyone can view public members"
  on public.public_members for select
  to anon, authenticated
  using (true);

grant select on public.public_members to anon, authenticated;
grant select on public.profiles to authenticated;

-- Intentionally no browser insert/update/delete policies on either table.
-- Manage approvals and public directory entries in the Supabase Dashboard as project owner.
