-- VimaSathi initial secure schema. Run in Supabase SQL editor.
create extension if not exists pgcrypto;
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text,
  role text not null default 'admin' check (role in ('admin','staff')),
  created_at timestamptz not null default now()
);
create table if not exists public.customers (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  phone text not null check (phone ~ '^[6-9][0-9]{9}$'),
  village text,
  preferred_language text default 'gu',
  notes text,
  created_at timestamptz not null default now()
);
create table if not exists public.policies (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  customer_name text not null,
  phone text not null check (phone ~ '^[6-9][0-9]{9}$'),
  category text not null check (category in ('Bike','Car','Health','Life','Commercial Vehicle','Personal Accident','Other')),
  policy_number text not null,
  insurer text not null,
  vehicle_number text,
  expiry_date date not null,
  od_expiry date,
  tp_expiry date,
  premium numeric(12,2) check (premium is null or premium >= 0),
  document_path text,
  created_at timestamptz not null default now(),
  unique(owner_id, policy_number)
);
create table if not exists public.reminder_logs (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  policy_id uuid references public.policies(id) on delete set null,
  channel text not null check(channel in ('in_app','whatsapp','email')),
  scheduled_for timestamptz,
  status text not null default 'queued',
  detail text,
  created_at timestamptz not null default now()
);
alter table public.profiles enable row level security;
alter table public.customers enable row level security;
alter table public.policies enable row level security;
alter table public.reminder_logs enable row level security;
create policy "profile own read" on public.profiles for select using (id=auth.uid());
create policy "profile own update" on public.profiles for update using (id=auth.uid()) with check (id=auth.uid());
create policy "customers owner access" on public.customers for all using (owner_id=auth.uid()) with check (owner_id=auth.uid());
create policy "policies owner access" on public.policies for all using (owner_id=auth.uid()) with check (owner_id=auth.uid());
create policy "reminders owner access" on public.reminder_logs for all using (owner_id=auth.uid()) with check (owner_id=auth.uid());
insert into storage.buckets (id,name,public,file_size_limit,allowed_mime_types)
values ('policy-documents','policy-documents',false,20971520,array['application/pdf'])
on conflict (id) do nothing;
create policy "private policy documents owner read" on storage.objects for select to authenticated using (bucket_id='policy-documents' and (storage.foldername(name))[1]=auth.uid()::text);
create policy "private policy documents owner insert" on storage.objects for insert to authenticated with check (bucket_id='policy-documents' and (storage.foldername(name))[1]=auth.uid()::text);
create policy "private policy documents owner delete" on storage.objects for delete to authenticated using (bucket_id='policy-documents' and (storage.foldername(name))[1]=auth.uid()::text);
