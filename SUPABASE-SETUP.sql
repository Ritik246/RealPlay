-- Run in Supabase Dashboard > SQL Editor > New query
create table if not exists public.realplay_admins (
 user_id uuid primary key references auth.users(id) on delete cascade,
 created_at timestamptz not null default now()
);
create table if not exists public.realplay_movies (
 id text primary key,
 movie_data jsonb not null,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
alter table public.realplay_admins enable row level security;
alter table public.realplay_movies enable row level security;
drop policy if exists "admins can read own admin row" on public.realplay_admins;
create policy "admins can read own admin row" on public.realplay_admins for select to authenticated using (user_id = auth.uid());
drop policy if exists "public can read movie catalogue" on public.realplay_movies;
create policy "public can read movie catalogue" on public.realplay_movies for select to anon, authenticated using (true);
drop policy if exists "admins can insert movies" on public.realplay_movies;
create policy "admins can insert movies" on public.realplay_movies for insert to authenticated with check (exists (select 1 from public.realplay_admins a where a.user_id = auth.uid()));
drop policy if exists "admins can update movies" on public.realplay_movies;
create policy "admins can update movies" on public.realplay_movies for update to authenticated using (exists (select 1 from public.realplay_admins a where a.user_id = auth.uid())) with check (exists (select 1 from public.realplay_admins a where a.user_id = auth.uid()));
drop policy if exists "admins can delete movies" on public.realplay_movies;
create policy "admins can delete movies" on public.realplay_movies for delete to authenticated using (exists (select 1 from public.realplay_admins a where a.user_id = auth.uid()));
grant usage on schema public to anon, authenticated;
grant select on public.realplay_movies to anon, authenticated;
grant select on public.realplay_admins to authenticated;
grant insert, update, delete on public.realplay_movies to authenticated;
insert into public.realplay_admins(user_id) values ('56769120-87f5-4d90-8180-8d3220bdab5a') on conflict(user_id) do nothing;
