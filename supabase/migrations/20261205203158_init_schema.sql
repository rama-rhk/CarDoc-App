-- CarDoc: initial schema (docs/SPEC.md §6, CLAUDE.md §2, NFR-07, NFR-14)

-- ───────────── Types ─────────────
create type public.car_relationship as enum ('owner', 'actual_user', 'family', 'company');
create type public.reminder_type as enum ('maintenance', 'registration', 'inspection', 'insurance', 'driving_license');

-- ───────────── Tables ─────────────
create table public.profiles (
  id uuid primary key references auth.users on delete cascade,
  full_name text not null,
  language text not null default 'ar' check (language in ('ar', 'en')),
  created_at timestamptz not null default now()
);

create table public.cars (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles on delete cascade,
  make text not null,
  model text not null,
  year int check (year between 1980 and 2030),
  plate_number text,
  odometer_km int check (odometer_km >= 0),
  owner_name text,
  relationship public.car_relationship not null default 'owner',
  registration_expiry date,
  color text check (color in ('white', 'silver', 'black', 'red', 'blue', 'grey', 'beige', 'green')),
  body_type text check (body_type in ('sedan_small', 'sedan_mid', 'suv_mid', 'suv_large', 'pickup', 'hatchback', 'van')),
  created_at timestamptz not null default now()
);

-- Active car: one field per user, so two active cars are impossible.
alter table public.profiles
  add column active_car_id uuid references public.cars on delete set null;

create table public.maintenance_records (
  id uuid primary key default gen_random_uuid(),
  car_id uuid not null references public.cars on delete cascade,
  user_id uuid not null references public.profiles on delete cascade,
  type text not null,
  service_date date not null,
  odometer_km int check (odometer_km >= 0),
  notes text
);

create table public.reminders (
  id uuid primary key default gen_random_uuid(),
  car_id uuid references public.cars on delete cascade,
  user_id uuid not null references public.profiles on delete cascade,
  type public.reminder_type not null,
  due_date date not null,
  is_done boolean not null default false,
  notify_days_before int not null default 7 check (notify_days_before >= 0),
  -- Driving license belongs to the user (no car); every other type needs a car.
  check ((type = 'driving_license') = (car_id is null))
);

create table public.ai_usage (
  user_id uuid not null references public.profiles on delete cascade,
  day date not null default current_date,
  chat_count int not null default 0,
  doc_count int not null default 0,
  primary key (user_id, day)
);

-- ───────────── Indexes ─────────────
create index cars_user_id_idx on public.cars (user_id);
create index maintenance_records_car_date_idx on public.maintenance_records (car_id, service_date desc);
create index maintenance_records_user_id_idx on public.maintenance_records (user_id);
create index reminders_user_id_idx on public.reminders (user_id);
create index reminders_car_id_idx on public.reminders (car_id);
-- FR-16: one driving-license reminder per user.
create unique index reminders_one_license_per_user on public.reminders (user_id)
  where type = 'driving_license';

-- ───────────── Triggers ─────────────

-- Create the profile on sign-up. The app sends full_name (and optionally language)
-- in the sign-up metadata.
create function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, full_name, language)
  values (
    new.id,
    coalesce(nullif(trim(new.raw_user_meta_data ->> 'full_name'), ''), split_part(new.email, '@', 1)),
    case when new.raw_user_meta_data ->> 'language' in ('ar', 'en')
         then new.raw_user_meta_data ->> 'language' else 'ar' end
  );
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- The first car a user adds becomes the active car.
create function public.set_first_car_active()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  update public.profiles
     set active_car_id = new.id
   where id = new.user_id
     and active_car_id is null;
  return new;
end;
$$;

create trigger on_car_created
  after insert on public.cars
  for each row execute function public.set_first_car_active();

-- active_car_id may only point to a car the same user owns.
create function public.check_active_car_owner()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.active_car_id is not null and not exists (
    select 1 from public.cars c
     where c.id = new.active_car_id and c.user_id = new.id
  ) then
    raise exception 'active_car_id must reference a car owned by this user';
  end if;
  return new;
end;
$$;

create trigger on_profile_active_car_change
  before insert or update of active_car_id on public.profiles
  for each row execute function public.check_active_car_owner();

-- Trigger functions are not meant to be called directly.
revoke execute on function public.handle_new_user() from public, anon, authenticated;
revoke execute on function public.set_first_car_active() from public, anon, authenticated;
revoke execute on function public.check_active_car_owner() from public, anon, authenticated;

-- ───────────── Row Level Security (NFR-07) ─────────────
alter table public.profiles enable row level security;
alter table public.cars enable row level security;
alter table public.maintenance_records enable row level security;
alter table public.reminders enable row level security;
alter table public.ai_usage enable row level security;

-- profiles: read and update own row. Created by trigger; deleted with the auth user (FR-05).
create policy "profiles: read own" on public.profiles
  for select to authenticated
  using (id = (select auth.uid()));

create policy "profiles: update own" on public.profiles
  for update to authenticated
  using (id = (select auth.uid()))
  with check (id = (select auth.uid()));

-- cars: full access to own cars.
create policy "cars: own" on public.cars
  for all to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

-- maintenance_records: own rows, and only on a car the user owns.
create policy "maintenance_records: own" on public.maintenance_records
  for all to authenticated
  using (user_id = (select auth.uid()))
  with check (
    user_id = (select auth.uid())
    and exists (
      select 1 from public.cars c
       where c.id = car_id and c.user_id = (select auth.uid())
    )
  );

-- reminders: own rows, and car_id (when set) must be a car the user owns.
create policy "reminders: own" on public.reminders
  for all to authenticated
  using (user_id = (select auth.uid()))
  with check (
    user_id = (select auth.uid())
    and (
      car_id is null
      or exists (
        select 1 from public.cars c
         where c.id = car_id and c.user_id = (select auth.uid())
      )
    )
  );

-- ai_usage: the app reads its own counter; only Edge Functions (service role) write it.
create policy "ai_usage: read own" on public.ai_usage
  for select to authenticated
  using (user_id = (select auth.uid()));

revoke insert, update, delete on public.ai_usage from anon, authenticated;
