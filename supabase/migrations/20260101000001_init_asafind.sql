-- AsaFind Phase 5 — Schéma complet + RLS
-- Exécuter dans Supabase Dashboard > SQL Editor OU via `supabase db push`
create extension if not exists pgcrypto;
create extension if not exists citext;

-- SOURCES
create table if not exists public.sources(
  id uuid primary key default gen_random_uuid(),
  name text not null, website_url text not null,
  source_type text not null check (source_type in ('job_board','company','ngo','freelance','internship','api','rss')),
  integration_type text not null check (integration_type in ('api','rss','manual_link')),
  is_active boolean default true, last_sync_at timestamptz, created_at timestamptz default now()
);
-- JOBS
create table if not exists public.jobs(
  id uuid primary key default gen_random_uuid(),
  title text not null, company text not null, description text,
  location text, country text default 'Madagascar',
  employment_type text check (employment_type in ('CDI','CDD','Stage','Freelance','Temps partiel','Temporaire','Volontariat','Formation')),
  work_mode text check (work_mode in ('Sur place','À distance','Hybride')),
  experience_level text, education_level text,
  salary_min numeric, salary_max numeric, currency text default 'MGA',
  published_at timestamptz, expires_at timestamptz,
  source_id uuid references public.sources(id) on delete set null,
  external_id text, original_url text not null,
  last_verified_at timestamptz, status text default 'active' check (status in ('active','expired','removed')),
  created_at timestamptz default now(),
  unique(source_id, external_id)
);
create index if not exists idx_jobs_published on public.jobs(published_at desc);
create index if not exists idx_jobs_location on public.jobs(location);
create index if not exists idx_jobs_status on public.jobs(status);
create index if not exists idx_jobs_search on public.jobs using gin(to_tsvector('french', coalesce(title,'') || ' ' || coalesce(company,'') || ' ' || coalesce(description,'')));

-- PROFILES (id = auth.users.id)
create table if not exists public.profiles(
  id uuid primary key references auth.users(id) on delete cascade,
  username citext unique not null, full_name text not null,
  email citext unique not null, preferred_language text default 'fr' check (preferred_language in ('fr','en')),
  created_at timestamptz default now(), updated_at timestamptz default now()
);
-- SECURITY QUESTIONS — JAMAIS lisible en direct
create table if not exists public.security_questions(
  id uuid primary key default gen_random_uuid(),
  user_id uuid unique not null references public.profiles(id) on delete cascade,
  question text not null, answer_hash text not null,
  created_at timestamptz default now(), updated_at timestamptz default now()
);
create table if not exists public.favorites(
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  job_id uuid not null references public.jobs(id) on delete cascade,
  created_at timestamptz default now(), unique(user_id, job_id)
);
create table if not exists public.saved_searches(
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  keywords text, location text, category text, employment_type text, work_mode text,
  notifications_enabled boolean default true, created_at timestamptz default now()
);
create table if not exists public.notifications(
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  job_id uuid references public.jobs(id) on delete set null,
  title text not null, message text not null, is_read boolean default false,
  created_at timestamptz default now()
);
create table if not exists public.sync_logs(
  id uuid primary key default gen_random_uuid(),
  source_id uuid references public.sources(id) on delete set null,
  status text, imported_count int default 0, updated_count int default 0,
  error_message text, created_at timestamptz default now()
);
-- Trigger updated_at profiles
create or replace function public.set_updated_at() returns trigger as $$ begin new.updated_at = now(); return new; end; $$ language plpgsql;
drop trigger if exists trg_profiles_updated on public.profiles;
create trigger trg_profiles_updated before update on public.profiles for each row execute function public.set_updated_at();

-- ============ RLS ============
alter table public.sources enable row level security;
alter table public.jobs enable row level security;
alter table public.profiles enable row level security;
alter table public.security_questions enable row level security;
alter table public.favorites enable row level security;
alter table public.saved_searches enable row level security;
alter table public.notifications enable row level security;
alter table public.sync_logs enable row level security;

-- Lecture publique : sources actives + jobs actifs
create policy "public_read_sources" on public.sources for select using (is_active = true);
create policy "public_read_jobs" on public.jobs for select using (status = 'active');
-- Aucune écriture client sur sources/jobs/sync_logs (Edge Functions avec service_role uniquement)
-- Profiles : lecture publique limitée (username) + owner full
create policy "profiles_select_own" on public.profiles for select using (auth.uid() = id);
create policy "profiles_insert_own" on public.profiles for insert with check (auth.uid() = id);
create policy "profiles_update_own" on public.profiles for update using (auth.uid() = id);
create policy "profiles_delete_own" on public.profiles for delete using (auth.uid() = id);
-- security_questions : AUCUNE policy SELECT/INSERT/UPDATE/DELETE client = totalement bloqué. Accès via fonctions SECURITY DEFINER uniquement (Phase 6).
-- Favorites / saved_searches / notifications : owner only
create policy "fav_owner" on public.favorites for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "saved_owner" on public.saved_searches for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "notif_owner" on public.notifications for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
-- sync_logs : aucune lecture client
