create extension if not exists pgcrypto;
create extension if not exists postgis;
create extension if not exists btree_gist;

do $$
begin
  create type public.user_role as enum ('client', 'professional', 'manager');
exception
  when duplicate_object then null;
end $$;

do $$
begin
  create type public.booking_status as enum (
    'pending',
    'confirmed',
    'completed',
    'cancelled'
  );
exception
  when duplicate_object then null;
end $$;

create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  role public.user_role not null default 'client',
  full_name text not null default '',
  avatar_url text,
  pix_key text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.establishments (
  id uuid primary key default gen_random_uuid(),
  manager_id uuid not null references public.profiles (id) on delete cascade,
  name text not null,
  description text not null default '',
  category text not null default 'beleza',
  address text not null default '',
  city text not null default '',
  state text not null default '',
  latitude double precision not null,
  longitude double precision not null,
  location geography(point, 4326) generated always as (
    st_setsrid(st_makepoint(longitude, latitude), 4326)::geography
  ) stored,
  phone text,
  cover_url text,
  is_open boolean not null default false,
  rating numeric(2, 1) not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists establishments_location_idx
  on public.establishments using gist (location);

create table if not exists public.services (
  id uuid primary key default gen_random_uuid(),
  establishment_id uuid not null references public.establishments (id)
    on delete cascade,
  name text not null,
  description text not null default '',
  duration_minutes integer not null
    check (duration_minutes between 5 and 480),
  price_cents integer not null check (price_cents >= 0),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists services_establishment_idx
  on public.services (establishment_id);

create table if not exists public.professionals (
  id uuid primary key default gen_random_uuid(),
  establishment_id uuid not null references public.establishments (id)
    on delete cascade,
  profile_id uuid references public.profiles (id) on delete set null,
  display_name text not null,
  specialty text,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create index if not exists professionals_establishment_idx
  on public.professionals (establishment_id);

create table if not exists public.service_professionals (
  service_id uuid not null references public.services (id) on delete cascade,
  professional_id uuid not null references public.professionals (id)
    on delete cascade,
  primary key (service_id, professional_id)
);

create table if not exists public.bookings (
  id uuid primary key default gen_random_uuid(),
  client_id uuid not null references public.profiles (id) on delete cascade,
  establishment_id uuid not null references public.establishments (id)
    on delete cascade,
  service_id uuid not null references public.services (id),
  professional_id uuid references public.professionals (id),
  starts_at timestamptz not null,
  ends_at timestamptz not null,
  status public.booking_status not null default 'pending',
  total_cents integer not null check (total_cents >= 0),
  deposit_cents integer not null check (deposit_cents >= 0),
  pix_txid text,
  pix_copy_paste text,
  checkin_at timestamptz,
  notes text,
  signature_path text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint bookings_period_valid check (ends_at > starts_at)
);

create index if not exists bookings_client_idx on public.bookings (client_id);
create index if not exists bookings_establishment_idx
  on public.bookings (establishment_id, starts_at);
create index if not exists bookings_professional_idx
  on public.bookings (professional_id, starts_at);

alter table public.bookings
  drop constraint if exists bookings_no_professional_overlap;

alter table public.bookings
  add constraint bookings_no_professional_overlap
  exclude using gist (
    professional_id with =,
    tstzrange(starts_at, ends_at, '[)') with &&
  )
  where (status <> 'cancelled');

create table if not exists public.execution_photos (
  id uuid primary key default gen_random_uuid(),
  booking_id uuid not null references public.bookings (id) on delete cascade,
  storage_path text not null,
  created_at timestamptz not null default now()
);

create table if not exists public.reviews (
  id uuid primary key default gen_random_uuid(),
  booking_id uuid not null unique references public.bookings (id)
    on delete cascade,
  client_id uuid not null references public.profiles (id) on delete cascade,
  rating integer not null check (rating between 1 and 5),
  comment text,
  created_at timestamptz not null default now()
);

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists profiles_set_updated_at on public.profiles;
create trigger profiles_set_updated_at
  before update on public.profiles
  for each row execute function public.set_updated_at();

drop trigger if exists establishments_set_updated_at on public.establishments;
create trigger establishments_set_updated_at
  before update on public.establishments
  for each row execute function public.set_updated_at();

drop trigger if exists services_set_updated_at on public.services;
create trigger services_set_updated_at
  before update on public.services
  for each row execute function public.set_updated_at();

drop trigger if exists bookings_set_updated_at on public.bookings;
create trigger bookings_set_updated_at
  before update on public.bookings
  for each row execute function public.set_updated_at();

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, full_name, role)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'full_name', ''),
    case
      when new.raw_user_meta_data ->> 'role' = 'manager'
        then 'manager'::public.user_role
      when new.raw_user_meta_data ->> 'role' = 'professional'
        then 'professional'::public.user_role
      else 'client'::public.user_role
    end
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

create or replace function public.current_user_role()
returns public.user_role
language sql
stable
security definer
set search_path = public
as $$
  select role from public.profiles where id = auth.uid();
$$;

create or replace function public.is_manager_of(p_establishment uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.establishments
    where id = p_establishment and manager_id = auth.uid()
  );
$$;

create or replace function public.is_professional_of(p_establishment uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.professionals
    where establishment_id = p_establishment and profile_id = auth.uid()
  );
$$;

create or replace function public.can_access_booking(p_booking uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.bookings b
    where b.id = p_booking
      and (
        b.client_id = auth.uid()
        or public.is_manager_of(b.establishment_id)
        or exists (
          select 1
          from public.professionals p
          where p.id = b.professional_id and p.profile_id = auth.uid()
        )
      )
  );
$$;

create or replace function public.search_salons(
  p_lat double precision,
  p_lng double precision,
  p_radius_km double precision default 5,
  p_category text default null,
  p_limit integer default 50
)
returns table (
  id uuid,
  name text,
  category text,
  address text,
  latitude double precision,
  longitude double precision,
  rating double precision,
  is_open boolean,
  cover_url text,
  distance_km double precision
)
language sql
stable
security invoker
set search_path = public
as $$
  select
    e.id,
    e.name,
    e.category,
    e.address,
    e.latitude,
    e.longitude,
    e.rating::double precision,
    e.is_open,
    e.cover_url,
    (
      st_distance(
        e.location,
        st_setsrid(st_makepoint(p_lng, p_lat), 4326)::geography
      ) / 1000.0
    ) as distance_km
  from public.establishments e
  where st_dwithin(
    e.location,
    st_setsrid(st_makepoint(p_lng, p_lat), 4326)::geography,
    p_radius_km * 1000
  )
    and (p_category is null or e.category = p_category)
  order by distance_km
  limit coalesce(p_limit, 50);
$$;

create or replace function public.checkin_booking(p_qr_payload text)
returns public.bookings
language plpgsql
security definer
set search_path = public
as $$
declare
  v_establishment uuid;
  v_booking public.bookings;
begin
  if auth.uid() is null then
    raise exception 'unauthenticated';
  end if;

  v_establishment := split_part(p_qr_payload, '/', -1)::uuid;

  select *
  into v_booking
  from public.bookings
  where client_id = auth.uid()
    and establishment_id = v_establishment
    and status in ('pending', 'confirmed')
    and starts_at between now() - interval '2 hours' and now() + interval '12 hours'
  order by starts_at
  limit 1;

  if not found then
    raise exception 'checkin_not_found';
  end if;

  update public.bookings
  set status = 'confirmed', checkin_at = now()
  where id = v_booking.id
  returning * into v_booking;

  return v_booking;
end;
$$;

alter table public.profiles enable row level security;
alter table public.establishments enable row level security;
alter table public.services enable row level security;
alter table public.professionals enable row level security;
alter table public.service_professionals enable row level security;
alter table public.bookings enable row level security;
alter table public.execution_photos enable row level security;
alter table public.reviews enable row level security;

drop policy if exists profiles_select_self on public.profiles;
create policy profiles_select_self on public.profiles
  for select to authenticated
  using (id = auth.uid());

drop policy if exists profiles_select_counterpart on public.profiles;
create policy profiles_select_counterpart on public.profiles
  for select to authenticated
  using (
    exists (
      select 1
      from public.bookings b
      join public.establishments e on e.id = b.establishment_id
      where b.client_id = profiles.id and e.manager_id = auth.uid()
    )
    or exists (
      select 1
      from public.bookings b
      join public.professionals p on p.id = b.professional_id
      where p.profile_id = profiles.id and b.client_id = auth.uid()
    )
  );

drop policy if exists profiles_update_self on public.profiles;
create policy profiles_update_self on public.profiles
  for update to authenticated
  using (id = auth.uid())
  with check (id = auth.uid());

drop policy if exists establishments_select_all on public.establishments;
create policy establishments_select_all on public.establishments
  for select to authenticated
  using (true);

drop policy if exists establishments_insert_manager on public.establishments;
create policy establishments_insert_manager on public.establishments
  for insert to authenticated
  with check (manager_id = auth.uid());

drop policy if exists establishments_update_manager on public.establishments;
create policy establishments_update_manager on public.establishments
  for update to authenticated
  using (manager_id = auth.uid())
  with check (manager_id = auth.uid());

drop policy if exists establishments_delete_manager on public.establishments;
create policy establishments_delete_manager on public.establishments
  for delete to authenticated
  using (manager_id = auth.uid());

drop policy if exists services_select_all on public.services;
create policy services_select_all on public.services
  for select to authenticated
  using (true);

drop policy if exists services_manage_manager on public.services;
create policy services_manage_manager on public.services
  for all to authenticated
  using (public.is_manager_of(establishment_id))
  with check (public.is_manager_of(establishment_id));

drop policy if exists professionals_select_all on public.professionals;
create policy professionals_select_all on public.professionals
  for select to authenticated
  using (true);

drop policy if exists professionals_manage_manager on public.professionals;
create policy professionals_manage_manager on public.professionals
  for all to authenticated
  using (public.is_manager_of(establishment_id))
  with check (public.is_manager_of(establishment_id));

drop policy if exists service_professionals_select_all
  on public.service_professionals;
create policy service_professionals_select_all on public.service_professionals
  for select to authenticated
  using (true);

drop policy if exists service_professionals_manage_manager
  on public.service_professionals;
create policy service_professionals_manage_manager
  on public.service_professionals
  for all to authenticated
  using (
    exists (
      select 1
      from public.services s
      where s.id = service_id and public.is_manager_of(s.establishment_id)
    )
  )
  with check (
    exists (
      select 1
      from public.services s
      where s.id = service_id and public.is_manager_of(s.establishment_id)
    )
  );

drop policy if exists bookings_select_participants on public.bookings;
create policy bookings_select_participants on public.bookings
  for select to authenticated
  using (
    client_id = auth.uid()
    or public.is_manager_of(establishment_id)
    or public.is_professional_of(establishment_id)
  );

drop policy if exists bookings_insert_client on public.bookings;
create policy bookings_insert_client on public.bookings
  for insert to authenticated
  with check (client_id = auth.uid());

drop policy if exists bookings_update_participants on public.bookings;
create policy bookings_update_participants on public.bookings
  for update to authenticated
  using (
    client_id = auth.uid()
    or public.is_manager_of(establishment_id)
    or public.is_professional_of(establishment_id)
  )
  with check (
    client_id = auth.uid()
    or public.is_manager_of(establishment_id)
    or public.is_professional_of(establishment_id)
  );

drop policy if exists bookings_delete_participants on public.bookings;
create policy bookings_delete_participants on public.bookings
  for delete to authenticated
  using (
    (client_id = auth.uid() and status = 'pending')
    or public.is_manager_of(establishment_id)
  );

drop policy if exists execution_photos_participants on public.execution_photos;
create policy execution_photos_participants on public.execution_photos
  for all to authenticated
  using (public.can_access_booking(booking_id))
  with check (public.can_access_booking(booking_id));

drop policy if exists reviews_select_all on public.reviews;
create policy reviews_select_all on public.reviews
  for select to authenticated
  using (true);

drop policy if exists reviews_insert_client on public.reviews;
create policy reviews_insert_client on public.reviews
  for insert to authenticated
  with check (
    client_id = auth.uid()
    and exists (
      select 1
      from public.bookings b
      where b.id = booking_id
        and b.client_id = auth.uid()
        and b.status = 'completed'
    )
  );

drop policy if exists reviews_update_client on public.reviews;
create policy reviews_update_client on public.reviews
  for update to authenticated
  using (client_id = auth.uid())
  with check (client_id = auth.uid());

drop policy if exists reviews_delete_client on public.reviews;
create policy reviews_delete_client on public.reviews
  for delete to authenticated
  using (client_id = auth.uid());

insert into storage.buckets (id, name, public)
values
  ('avatars', 'avatars', true),
  ('service-photos', 'service-photos', false),
  ('signatures', 'signatures', false)
on conflict (id) do nothing;

drop policy if exists glow_storage_public_avatars on storage.objects;
create policy glow_storage_public_avatars on storage.objects
  for select
  using (bucket_id = 'avatars');

drop policy if exists glow_storage_owner_read on storage.objects;
create policy glow_storage_owner_read on storage.objects
  for select to authenticated
  using (
    bucket_id in ('service-photos', 'signatures')
    and (storage.foldername(name))[1] = auth.uid()::text
  );

drop policy if exists glow_storage_owner_write on storage.objects;
create policy glow_storage_owner_write on storage.objects
  for insert to authenticated
  with check (
    bucket_id in ('avatars', 'service-photos', 'signatures')
    and (storage.foldername(name))[1] = auth.uid()::text
  );

drop policy if exists glow_storage_owner_update on storage.objects;
create policy glow_storage_owner_update on storage.objects
  for update to authenticated
  using (
    bucket_id in ('avatars', 'service-photos', 'signatures')
    and (storage.foldername(name))[1] = auth.uid()::text
  )
  with check (
    bucket_id in ('avatars', 'service-photos', 'signatures')
    and (storage.foldername(name))[1] = auth.uid()::text
  );

drop policy if exists glow_storage_owner_delete on storage.objects;
create policy glow_storage_owner_delete on storage.objects
  for delete to authenticated
  using (
    bucket_id in ('avatars', 'service-photos', 'signatures')
    and (storage.foldername(name))[1] = auth.uid()::text
  );
