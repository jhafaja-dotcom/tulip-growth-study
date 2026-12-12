-- Run this once in the Supabase SQL Editor. No owner email or user ID is stored in this public file.

create table if not exists public.plant_records (
  id uuid primary key default gen_random_uuid(),
  plant smallint not null check (plant in (1, 2)),
  observation_date date not null,
  height_cm numeric(6, 1) not null check (height_cm >= 0),
  leaf_count integer not null check (leaf_count >= 0),
  growth_stage text not null,
  created_at timestamptz not null default now()
);

alter table public.plant_records enable row level security;
revoke all on table public.plant_records from anon, authenticated;
grant select on table public.plant_records to anon, authenticated;
grant insert, update, delete on table public.plant_records to authenticated;

drop policy if exists "Anyone can view plant records" on public.plant_records;
create policy "Anyone can view plant records"
  on public.plant_records for select
  to anon, authenticated
  using (true);

drop policy if exists "Owner can add plant records" on public.plant_records;
create policy "Owner can add plant records"
  on public.plant_records for insert
  to authenticated
  with check ((auth.jwt() -> 'app_metadata' ->> 'tulip_owner') = 'true');

drop policy if exists "Owner can edit plant records" on public.plant_records;
create policy "Owner can edit plant records"
  on public.plant_records for update
  to authenticated
  using ((auth.jwt() -> 'app_metadata' ->> 'tulip_owner') = 'true')
  with check ((auth.jwt() -> 'app_metadata' ->> 'tulip_owner') = 'true');

drop policy if exists "Owner can delete plant records" on public.plant_records;
create policy "Owner can delete plant records"
  on public.plant_records for delete
  to authenticated
  using ((auth.jwt() -> 'app_metadata' ->> 'tulip_owner') = 'true');
