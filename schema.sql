-- SOC4 Outbound Management 2027: additional tables
-- Run this AFTER the existing Inventory schema.sql in the same Supabase project.
-- Existing ob_items / ob_transactions / ob_loans tables are not modified.

create extension if not exists pgcrypto;

create table if not exists public.socw_timestamps (
  id uuid primary key default gen_random_uuid(),
  event_date date not null,
  event_time time not null,
  activity_type text not null,
  hub text,
  staff_code text,
  staff_name text not null,
  note text,
  created_by uuid references auth.users(id),
  created_at timestamptz not null default now()
);

create table if not exists public.socw_staff (
  id uuid primary key default gen_random_uuid(),
  employee_id text not null unique,
  full_name text not null,
  sub text,
  department text not null check (department in ('OBS','OBD')),
  position text,
  fte numeric(5,2) not null default 1 check (fte >= 0),
  active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.socw_shifts (
  id uuid primary key default gen_random_uuid(),
  staff_id uuid not null references public.socw_staff(id) on delete cascade,
  work_date date not null,
  shift_code text not null,
  ot_hours numeric(5,2) not null default 0 check (ot_hours >= 0),
  note text,
  created_at timestamptz not null default now(),
  unique(staff_id, work_date)
);

create table if not exists public.socw_daily_reports (
  id uuid primary key default gen_random_uuid(),
  report_date date not null,
  hub text not null default 'SOCW',
  outbound_total integer not null default 0 check (outbound_total >= 0),
  ontime_total integer not null default 0 check (ontime_total >= 0),
  late_total integer not null default 0 check (late_total >= 0),
  remarks text,
  entered_by uuid references auth.users(id),
  created_at timestamptz not null default now(),
  unique(report_date, hub)
);

create index if not exists idx_socw_timestamps_date on public.socw_timestamps(event_date);
create index if not exists idx_socw_shifts_date on public.socw_shifts(work_date);
create index if not exists idx_socw_reports_date on public.socw_daily_reports(report_date);

alter table public.socw_timestamps enable row level security;
alter table public.socw_staff enable row level security;
alter table public.socw_shifts enable row level security;
alter table public.socw_daily_reports enable row level security;

-- Initial internal-team policy: authenticated users can read and edit.
-- Replace with role-based policies before broad production rollout.
do $$
declare t text;
begin
  foreach t in array array['socw_timestamps','socw_staff','socw_shifts','socw_daily_reports']
  loop
    execute format('drop policy if exists "%I_authenticated_all" on public.%I', t, t);
    execute format('create policy "%I_authenticated_all" on public.%I for all to authenticated using (true) with check (true)', t, t);
  end loop;
end $$;
