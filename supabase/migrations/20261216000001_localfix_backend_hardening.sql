-- ============================================================================
-- LocalFix Production Backend Schema, Triggers, RPCs & Row Level Security
-- Compatible with existing Supabase tables on raxpwncersytzfoytqwo.supabase.co
-- Run this idempotent migration in Supabase Dashboard -> SQL Editor.
-- ============================================================================

create extension if not exists pgcrypto;

-- 1. Helper function: strict admin check (never trusts client-supplied role)
create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.profiles
    where id = auth.uid()
      and role::text = 'admin'
  );
$$;

-- 2. Profiles hardening (user_id = id = auth.users.id)
alter table public.profiles
  add column if not exists city text,
  add column if not exists address text;

-- Safe profile creation on auth.users signup
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  requested_role text;
  safe_role text;
begin
  requested_role := coalesce(new.raw_user_meta_data ->> 'role', 'customer');
  -- Never allow self-assignment of admin role from client metadata
  if requested_role in ('customer', 'technician') then
    safe_role := requested_role;
  else
    safe_role := 'customer';
  end if;

  insert into public.profiles (id, full_name, phone, email, role, city, address)
  values (
    new.id,
    coalesce(nullif(trim(new.raw_user_meta_data ->> 'full_name'), ''), split_part(coalesce(new.email, 'User'), '@', 1)),
    nullif(trim(coalesce(new.phone, new.raw_user_meta_data ->> 'phone', '')), ''),
    new.email,
    safe_role,
    nullif(trim(coalesce(new.raw_user_meta_data ->> 'city', '')), ''),
    nullif(trim(coalesce(new.raw_user_meta_data ->> 'address', '')), '')
  )
  on conflict (id) do update
    set email = coalesce(excluded.email, public.profiles.email),
        phone = coalesce(excluded.phone, public.profiles.phone),
        updated_at = now();

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- Prevent non-admin role escalation to 'admin'
create or replace function public.guard_profile_role_change()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  new.updated_at := now();
  if new.role::text is distinct from old.role::text then
    if not public.is_admin() and auth.role() <> 'service_role' then
      -- Only allow onboarding toggle between customer <-> technician for own profile
      if new.id <> auth.uid() or new.role::text not in ('customer', 'technician') then
        raise exception 'Unauthorized role modification';
      end if;
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists trg_guard_profile_role_change on public.profiles;
create trigger trg_guard_profile_role_change
  before update on public.profiles
  for each row execute function public.guard_profile_role_change();

-- 3. Service Categories seed completeness
insert into public.service_categories (name, description, icon, is_active)
select 'Other', 'Other local home & maintenance services', 'more', true
where not exists (
  select 1 from public.service_categories where lower(name) = 'other'
);

-- 4. Technicians extensions & server-enforced integrity
alter table public.technicians
  add column if not exists skills text[] not null default '{}',
  add column if not exists service_locations text[] not null default '{}',
  add column if not exists city text not null default 'Nellore',
  add column if not exists latitude double precision,
  add column if not exists longitude double precision,
  add column if not exists working_hours text default 'Mon–Sat · 8:00 AM–7:00 PM',
  add column if not exists total_completed_jobs integer not null default 0,
  add column if not exists on_time_rate integer not null default 98;

create or replace function public.guard_technician_sensitive_fields()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if tg_op = 'INSERT' then
    if not public.is_admin() and auth.role() <> 'service_role' then
      new.verification_status := 'pending';
      new.average_rating := 0;
      new.total_reviews := 0;
      new.total_completed_jobs := 0;
    end if;
    return new;
  end if;

  new.updated_at := now();
  if not public.is_admin() and auth.role() <> 'service_role' then
    new.verification_status := old.verification_status;
    new.average_rating := old.average_rating;
    new.total_reviews := old.total_reviews;
    new.total_completed_jobs := old.total_completed_jobs;
  end if;
  return new;
end;
$$;

drop trigger if exists trg_guard_technician_sensitive_fields on public.technicians;
create trigger trg_guard_technician_sensitive_fields
  before insert or update on public.technicians
  for each row execute function public.guard_technician_sensitive_fields();

-- 5. Bookings extensions & strict state-machine validation
alter table public.bookings
  add column if not exists service_city text,
  add column if not exists issue_images text[] not null default '{}',
  add column if not exists rejection_reason text,
  add column if not exists accepted_at timestamptz,
  add column if not exists completed_at timestamptz,
  add column if not exists cancelled_at timestamptz;

create or replace function public.generate_booking_number()
returns trigger
language plpgsql
as $$
begin
  if new.booking_number is null or length(trim(new.booking_number)) = 0 then
    new.booking_number := '#LF-' || to_char(now(), 'YYMMDD') || lpad((floor(random() * 9000 + 1000))::int::text, 4, '0');
  end if;
  if new.status is null then
    new.status := 'pending';
  end if;
  return new;
end;
$$;

drop trigger if exists trg_generate_booking_number on public.bookings;
create trigger trg_generate_booking_number
  before insert on public.bookings
  for each row execute function public.generate_booking_number();

create or replace function public.validate_booking_transition()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  tech_profile_id uuid;
  caller_id uuid := auth.uid();
  is_customer boolean;
  is_assigned_tech boolean;
  old_status text := old.status::text;
  new_status text := new.status::text;
begin
  new.updated_at := now();
  if new_status = old_status then
    return new;
  end if;

  if auth.role() = 'service_role' or public.is_admin() then
    return new;
  end if;

  select profile_id into tech_profile_id
  from public.technicians
  where id = old.technician_id;

  is_customer := (caller_id = old.customer_id);
  is_assigned_tech := (caller_id = tech_profile_id);

  if not is_customer and not is_assigned_tech then
    raise exception 'Unauthorized booking access';
  end if;

  if old_status = 'pending' and new_status = 'accepted' then
    if not is_assigned_tech then
      raise exception 'Only the assigned technician can accept a booking';
    end if;
    new.accepted_at := now();
  elsif old_status = 'pending' and new_status = 'rejected' then
    if not is_assigned_tech then
      raise exception 'Only the assigned technician can reject a booking';
    end if;
  elsif old_status = 'pending' and new_status = 'cancelled' then
    if not is_customer then
      raise exception 'Only the customer can cancel a pending booking';
    end if;
    new.cancelled_at := now();
  elsif old_status = 'accepted' and new_status = 'completed' then
    if not is_assigned_tech then
      raise exception 'Only the assigned technician can mark a booking completed';
    end if;
    new.completed_at := now();
    update public.technicians
      set total_completed_jobs = coalesce(total_completed_jobs, 0) + 1
      where id = old.technician_id;
  elsif old_status = 'accepted' and new_status = 'cancelled' then
    new.cancelled_at := now();
  else
    raise exception 'Invalid booking transition from % to %', old_status, new_status;
  end if;

  return new;
end;
$$;

drop trigger if exists trg_validate_booking_transition on public.bookings;
create trigger trg_validate_booking_transition
  before update on public.bookings
  for each row execute function public.validate_booking_transition();

-- Notification trigger for booking lifecycle events
alter table public.notifications
  add column if not exists related_id uuid;

create or replace function public.notify_booking_events()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  tech_profile_id uuid;
  cust_name text;
begin
  select profile_id into tech_profile_id from public.technicians where id = new.technician_id;
  select full_name into cust_name from public.profiles where id = new.customer_id;

  if tg_op = 'INSERT' then
    if tech_profile_id is not null then
      insert into public.notifications (recipient_id, notification_type, title, message, related_id)
      values (
        tech_profile_id,
        'booking_request',
        'New booking request',
        coalesce(cust_name, 'A customer') || ' requested a service for ' || coalesce(new.scheduled_date::text, '') || ' ' || coalesce(new.scheduled_time::text, ''),
        new.id
      );
    end if;
    return new;
  end if;

  if new.status::text is distinct from old.status::text then
    if new.status::text = 'accepted' then
      insert into public.notifications (recipient_id, notification_type, title, message, related_id)
      values (
        new.customer_id,
        'booking_accepted',
        'Booking accepted',
        'Your booking ' || coalesce(new.booking_number, '') || ' has been accepted.',
        new.id
      );
    elsif new.status::text = 'rejected' then
      insert into public.notifications (recipient_id, notification_type, title, message, related_id)
      values (
        new.customer_id,
        'booking_rejected',
        'Booking declined',
        'Your booking ' || coalesce(new.booking_number, '') || ' was declined by the technician.',
        new.id
      );
    elsif new.status::text = 'completed' then
      insert into public.notifications (recipient_id, notification_type, title, message, related_id)
      values (
        new.customer_id,
        'booking_completed',
        'Service completed',
        'Booking ' || coalesce(new.booking_number, '') || ' is complete. Share your feedback!',
        new.id
      );
    elsif new.status::text = 'cancelled' and tech_profile_id is not null then
      insert into public.notifications (recipient_id, notification_type, title, message, related_id)
      values (
        tech_profile_id,
        'booking_rejected',
        'Booking cancelled',
        'Booking ' || coalesce(new.booking_number, '') || ' was cancelled.',
        new.id
      );
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists trg_notify_booking_events on public.bookings;
create trigger trg_notify_booking_events
  after insert or update on public.bookings
  for each row execute function public.notify_booking_events();

-- 6. Reviews hardening: one review per completed booking + auto-recalculate rating
alter table public.reviews
  add column if not exists tags text[] not null default '{}';

do $$
begin
  if not exists (
    select 1 from pg_constraint where conname = 'reviews_booking_id_unique'
  ) then
    alter table public.reviews add constraint reviews_booking_id_unique unique (booking_id);
  end if;
end $$;

create or replace function public.validate_and_sync_review()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  b_record record;
begin
  if new.rating < 1 or new.rating > 5 then
    raise exception 'Rating must be between 1 and 5';
  end if;

  select id, customer_id, technician_id, status::text as status_text
  into b_record
  from public.bookings
  where id = new.booking_id;

  if not found then
    raise exception 'Booking not found';
  end if;

  if b_record.customer_id <> auth.uid() and auth.role() <> 'service_role' then
    raise exception 'Only the booking customer can leave a review';
  end if;

  if b_record.status_text <> 'completed' then
    raise exception 'Only completed bookings can be reviewed';
  end if;

  new.customer_id := b_record.customer_id;
  new.technician_id := b_record.technician_id;
  return new;
end;
$$;

drop trigger if exists trg_validate_review on public.reviews;
create trigger trg_validate_review
  before insert on public.reviews
  for each row execute function public.validate_and_sync_review();

create or replace function public.recalculate_technician_rating()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  update public.technicians
  set average_rating = coalesce((select round(avg(rating)::numeric, 2) from public.reviews where technician_id = new.technician_id), 0),
      total_reviews = (select count(*) from public.reviews where technician_id = new.technician_id),
      updated_at = now()
  where id = new.technician_id;
  return new;
end;
$$;

drop trigger if exists trg_recalculate_technician_rating on public.reviews;
create trigger trg_recalculate_technician_rating
  after insert or update on public.reviews
  for each row execute function public.recalculate_technician_rating();

-- 7. Manual Verification Admin RPC (only authorized admins)
create or replace function public.admin_review_verification(
  p_record_id uuid,
  p_decision text,
  p_admin_notes text default null
)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_tech_id uuid;
  v_profile_id uuid;
begin
  if not public.is_admin() then
    raise exception 'Administrator privileges required';
  end if;
  if p_decision not in ('approved', 'rejected', 'pending') then
    raise exception 'Invalid verification decision';
  end if;

  update public.verification_records
  set verification_status = p_decision,
      admin_notes = p_admin_notes,
      reviewed_by = auth.uid(),
      reviewed_at = now()
  where id = p_record_id
  returning technician_id into v_tech_id;

  if v_tech_id is null then
    raise exception 'Verification record not found';
  end if;

  update public.technicians
  set verification_status = p_decision,
      updated_at = now()
  where id = v_tech_id
  returning profile_id into v_profile_id;

  if v_profile_id is not null then
    insert into public.notifications (recipient_id, notification_type, title, message, related_id)
    values (
      v_profile_id,
      'verification_update',
      case when p_decision = 'approved' then 'Verification approved' else 'Verification update' end,
      case when p_decision = 'approved'
        then 'Your LocalFix technician profile is approved and visible to customers.'
        else coalesce(p_admin_notes, 'Your verification requires attention.')
      end,
      p_record_id
    );
  end if;
end;
$$;

-- 8. Supporting tables for Saved Professionals & User Preferences
create table if not exists public.saved_technicians (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid not null references public.profiles(id) on delete cascade,
  technician_id uuid not null references public.technicians(id) on delete cascade,
  created_at timestamptz not null default now(),
  unique (customer_id, technician_id)
);

create table if not exists public.user_preferences (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  share_live_location boolean not null default false,
  pref_booking_updates boolean not null default true,
  pref_messages boolean not null default true,
  pref_offers boolean not null default false,
  pref_security boolean not null default true,
  privacy_location boolean not null default true,
  privacy_profile_visibility boolean not null default true,
  privacy_personalized boolean not null default false,
  saved_upi_id text,
  updated_at timestamptz not null default now()
);

-- 9. Row Level Security Policies
alter table public.profiles enable row level security;
alter table public.service_categories enable row level security;
alter table public.technicians enable row level security;
alter table public.technician_services enable row level security;
alter table public.verification_records enable row level security;
alter table public.addresses enable row level security;
alter table public.bookings enable row level security;
alter table public.reviews enable row level security;
alter table public.notifications enable row level security;
alter table public.saved_technicians enable row level security;
alter table public.user_preferences enable row level security;

-- Profiles policies
drop policy if exists "profiles_select_public_or_own" on public.profiles;
create policy "profiles_select_public_or_own" on public.profiles
  for select using (
    id = auth.uid()
    or public.is_admin()
    or exists (select 1 from public.technicians t where t.profile_id = profiles.id and t.verification_status::text = 'approved')
    or exists (select 1 from public.bookings b join public.technicians t on t.id = b.technician_id where b.customer_id = profiles.id and t.profile_id = auth.uid())
  );

drop policy if exists "profiles_insert_own" on public.profiles;
create policy "profiles_insert_own" on public.profiles
  for insert with check (id = auth.uid() and role::text in ('customer', 'technician'));

drop policy if exists "profiles_update_own" on public.profiles;
create policy "profiles_update_own" on public.profiles
  for update using (id = auth.uid() or public.is_admin());

-- Service Categories policies
drop policy if exists "service_categories_read_all" on public.service_categories;
create policy "service_categories_read_all" on public.service_categories
  for select using (is_active = true or public.is_admin());

-- Technicians policies
drop policy if exists "technicians_select_approved_or_own" on public.technicians;
create policy "technicians_select_approved_or_own" on public.technicians
  for select using (
    verification_status::text = 'approved'
    or profile_id = auth.uid()
    or public.is_admin()
  );

drop policy if exists "technicians_insert_own" on public.technicians;
create policy "technicians_insert_own" on public.technicians
  for insert with check (profile_id = auth.uid());

drop policy if exists "technicians_update_own" on public.technicians;
create policy "technicians_update_own" on public.technicians
  for update using (profile_id = auth.uid() or public.is_admin());

-- Technician Services policies
drop policy if exists "technician_services_read_all" on public.technician_services;
create policy "technician_services_read_all" on public.technician_services
  for select using (true);

drop policy if exists "technician_services_manage_own" on public.technician_services;
create policy "technician_services_manage_own" on public.technician_services
  for all using (
    exists (select 1 from public.technicians t where t.id = technician_services.technician_id and t.profile_id = auth.uid())
    or public.is_admin()
  );

-- Verification Records policies
drop policy if exists "verification_select_own_or_admin" on public.verification_records;
create policy "verification_select_own_or_admin" on public.verification_records
  for select using (
    exists (select 1 from public.technicians t where t.id = verification_records.technician_id and t.profile_id = auth.uid())
    or public.is_admin()
  );

drop policy if exists "verification_insert_own" on public.verification_records;
create policy "verification_insert_own" on public.verification_records
  for insert with check (
    exists (select 1 from public.technicians t where t.id = verification_records.technician_id and t.profile_id = auth.uid())
    and verification_status::text = 'pending'
  );

drop policy if exists "verification_admin_update" on public.verification_records;
create policy "verification_admin_update" on public.verification_records
  for update using (public.is_admin());

-- Addresses policies
drop policy if exists "addresses_manage_own" on public.addresses;
create policy "addresses_manage_own" on public.addresses
  for all using (customer_id = auth.uid())
  with check (customer_id = auth.uid());

-- Bookings policies
drop policy if exists "bookings_select_participants" on public.bookings;
create policy "bookings_select_participants" on public.bookings
  for select using (
    customer_id = auth.uid()
    or public.is_admin()
    or exists (select 1 from public.technicians t where t.id = bookings.technician_id and t.profile_id = auth.uid())
  );

drop policy if exists "bookings_insert_customer" on public.bookings;
create policy "bookings_insert_customer" on public.bookings
  for insert with check (
    customer_id = auth.uid()
    and status::text = 'pending'
  );

drop policy if exists "bookings_update_participants" on public.bookings;
create policy "bookings_update_participants" on public.bookings
  for update using (
    customer_id = auth.uid()
    or public.is_admin()
    or exists (select 1 from public.technicians t where t.id = bookings.technician_id and t.profile_id = auth.uid())
  );

-- Reviews policies
drop policy if exists "reviews_select_all" on public.reviews;
create policy "reviews_select_all" on public.reviews
  for select using (true);

drop policy if exists "reviews_insert_customer" on public.reviews;
create policy "reviews_insert_customer" on public.reviews
  for insert with check (customer_id = auth.uid());

-- Notifications policies
drop policy if exists "notifications_select_own" on public.notifications;
create policy "notifications_select_own" on public.notifications
  for select using (recipient_id = auth.uid());

drop policy if exists "notifications_update_own" on public.notifications;
create policy "notifications_update_own" on public.notifications
  for update using (recipient_id = auth.uid());

-- Saved Technicians & Preferences policies
drop policy if exists "saved_technicians_manage_own" on public.saved_technicians;
create policy "saved_technicians_manage_own" on public.saved_technicians
  for all using (customer_id = auth.uid())
  with check (customer_id = auth.uid());

drop policy if exists "user_preferences_manage_own" on public.user_preferences;
create policy "user_preferences_manage_own" on public.user_preferences
  for all using (user_id = auth.uid())
  with check (user_id = auth.uid());

-- 10. Storage Buckets & Access Policies
insert into storage.buckets (id, name, public)
values
  ('profile-images', 'profile-images', true),
  ('technician-documents', 'technician-documents', false),
  ('service-images', 'service-images', false)
on conflict (id) do nothing;

-- Profile images: public read, owner folder write
drop policy if exists "profile_images_read" on storage.objects;
create policy "profile_images_read" on storage.objects
  for select using (bucket_id = 'profile-images');

drop policy if exists "profile_images_owner_write" on storage.objects;
create policy "profile_images_owner_write" on storage.objects
  for insert with check (
    bucket_id = 'profile-images'
    and auth.uid()::text = (storage.foldername(name))[1]
  );

drop policy if exists "profile_images_owner_update" on storage.objects;
create policy "profile_images_owner_update" on storage.objects
  for update using (
    bucket_id = 'profile-images'
    and auth.uid()::text = (storage.foldername(name))[1]
  );

-- Technician documents: private, owner or admin only
drop policy if exists "tech_docs_owner_or_admin_read" on storage.objects;
create policy "tech_docs_owner_or_admin_read" on storage.objects
  for select using (
    bucket_id = 'technician-documents'
    and (auth.uid()::text = (storage.foldername(name))[1] or public.is_admin())
  );

drop policy if exists "tech_docs_owner_write" on storage.objects;
create policy "tech_docs_owner_write" on storage.objects
  for insert with check (
    bucket_id = 'technician-documents'
    and auth.uid()::text = (storage.foldername(name))[1]
  );

-- Service images: authenticated upload in own folder, participant read
drop policy if exists "service_images_auth_read" on storage.objects;
create policy "service_images_auth_read" on storage.objects
  for select using (
    bucket_id = 'service-images'
    and auth.role() = 'authenticated'
  );

drop policy if exists "service_images_owner_write" on storage.objects;
create policy "service_images_owner_write" on storage.objects
  for insert with check (
    bucket_id = 'service-images'
    and auth.uid()::text = (storage.foldername(name))[1]
  );

-- 11. Mobile-number or email login resolution helper (allows mobile + password sign-in)
create or replace function public.resolve_login_identifier(p_identifier text)
returns text
language plpgsql
security definer
set search_path = public, auth
as $$
declare
  cleaned text := trim(coalesce(p_identifier, ''));
  digits text := regexp_replace(cleaned, '\D', '', 'g');
  last10 text;
  matched_email text;
begin
  if cleaned = '' then
    return null;
  end if;

  if position('@' in cleaned) > 0 then
    return lower(cleaned);
  end if;

  if length(digits) >= 10 then
    last10 := right(digits, 10);
    select p.email into matched_email
    from public.profiles p
    where right(regexp_replace(coalesce(p.phone, ''), '\D', '', 'g'), 10) = last10
      and nullif(trim(coalesce(p.email, '')), '') is not null
    order by p.created_at asc
    limit 1;

    if matched_email is null then
      select u.email into matched_email
      from auth.users u
      where right(regexp_replace(coalesce(u.phone, u.raw_user_meta_data ->> 'phone', ''), '\D', '', 'g'), 10) = last10
        and nullif(trim(coalesce(u.email, '')), '') is not null
      order by u.created_at asc
      limit 1;
    end if;

    return matched_email;
  end if;

  return null;
end;
$$;

grant execute on function public.resolve_login_identifier(text) to anon, authenticated;

-- 12. Enable Supabase Realtime replication for live discovery, bookings & notifications
do $$
begin
  begin
    alter publication supabase_realtime add table public.technicians;
  exception when duplicate_object then null;
  end;
  begin
    alter publication supabase_realtime add table public.bookings;
  exception when duplicate_object then null;
  end;
  begin
    alter publication supabase_realtime add table public.notifications;
  exception when duplicate_object then null;
  end;
end $$;
