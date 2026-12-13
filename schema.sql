-- REVIEW ME MVP database schema (PostgreSQL / Supabase)
create extension if not exists pgcrypto;

create type public.account_role as enum ('customer', 'worker', 'admin');
create type public.job_status as enum ('requested', 'accepted', 'completed', 'cancelled', 'disputed');

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  role public.account_role not null default 'customer',
  display_name text not null,
  phone text,
  bio text,
  avatar_url text,
  profession text,
  country text not null default 'Nigeria',
  state text,
  city text,
  service_radius_km integer,
  is_verified boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint worker_profession_required check (role <> 'worker' or profession is not null)
);

create table public.work_posts (
  id uuid primary key default gen_random_uuid(),
  worker_id uuid not null references public.profiles(id) on delete cascade,
  caption text not null,
  media_urls text[] not null default '{}',
  service_category text not null,
  city text,
  state text,
  created_at timestamptz not null default now(),
  is_published boolean not null default true
);

create table public.service_jobs (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid not null references public.profiles(id),
  worker_id uuid not null references public.profiles(id),
  description text not null,
  status public.job_status not null default 'requested',
  agreed_amount_ngn numeric(12,2),
  completed_at timestamptz,
  review_token_hash text unique,
  review_token_expires_at timestamptz,
  created_at timestamptz not null default now(),
  constraint different_customer_worker check (customer_id <> worker_id)
);

create table public.reviews (
  id uuid primary key default gen_random_uuid(),
  job_id uuid not null unique references public.service_jobs(id),
  customer_id uuid not null references public.profiles(id),
  worker_id uuid not null references public.profiles(id),
  rating smallint not null check (rating between 1 and 5),
  comment text,
  is_verified boolean not null default true,
  created_at timestamptz not null default now()
);

create index profiles_discovery_idx on public.profiles(role, profession, state, city) where role = 'worker';
create index work_posts_feed_idx on public.work_posts(created_at desc) where is_published = true;
create index service_jobs_worker_idx on public.service_jobs(worker_id, created_at desc);
create index reviews_worker_idx on public.reviews(worker_id, created_at desc);

alter table public.profiles enable row level security;
alter table public.work_posts enable row level security;
alter table public.service_jobs enable row level security;
alter table public.reviews enable row level security;

-- Public directory: only worker profiles are public. A user's own profile is always readable.
create policy "Public can view worker profiles" on public.profiles for select using (role = 'worker' or auth.uid() = id);
create policy "Users create own profile" on public.profiles for insert with check (auth.uid() = id and role in ('customer','worker'));
create policy "Users update own profile" on public.profiles for update using (auth.uid() = id) with check (auth.uid() = id and role <> 'admin');

create policy "Public can view published work" on public.work_posts for select using (is_published = true);
create policy "Workers create own work posts" on public.work_posts for insert with check (auth.uid() = worker_id and exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'worker'));
create policy "Workers update own work posts" on public.work_posts for update using (auth.uid() = worker_id) with check (auth.uid() = worker_id);
create policy "Workers delete own work posts" on public.work_posts for delete using (auth.uid() = worker_id);

create policy "Job parties can view jobs" on public.service_jobs for select using (auth.uid() = customer_id or auth.uid() = worker_id);
create policy "Customers create jobs" on public.service_jobs for insert with check (auth.uid() = customer_id);
create policy "Job parties update jobs" on public.service_jobs for update using (auth.uid() = customer_id or auth.uid() = worker_id) with check (auth.uid() = customer_id or auth.uid() = worker_id);

create policy "Public can view reviews" on public.reviews for select using (true);
-- Reviews must be inserted through a trusted server-side function that validates a completed job,
-- matching customer, one-time review token, and token expiry. Do not expose direct INSERT to anon/authenticated.

-- IMPORTANT: Keep service-role keys server-side only. Implement review submission as a server action/API
-- or Postgres function with strict checks before enabling review writes.
