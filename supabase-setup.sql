-- Gadget Guide BD: Supabase SQL Editor-এ একবার রান করুন
create extension if not exists pgcrypto;

create table if not exists public.admin_users (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  category text not null,
  price numeric(12,2) not null default 0 check (price >= 0),
  rating numeric(2,1) not null default 0 check (rating >= 0 and rating <= 5),
  battery text default '',
  warranty text default '',
  icon text default '📦',
  image_url text default '',
  pros jsonb not null default '[]'::jsonb,
  link text not null,
  pick boolean not null default false,
  published boolean not null default false,
  created_at timestamptz not null default now()
);

alter table public.admin_users enable row level security;
alter table public.products enable row level security;

drop policy if exists "admin can read own row" on public.admin_users;
create policy "admin can read own row" on public.admin_users
for select to authenticated using (user_id = auth.uid());

drop policy if exists "public read published products" on public.products;
create policy "public read published products" on public.products
for select to anon, authenticated using (
  published = true or exists (
    select 1 from public.admin_users a where a.user_id = auth.uid()
  )
);

drop policy if exists "admins manage products" on public.products;
create policy "admins manage products" on public.products
for all to authenticated using (
  exists (select 1 from public.admin_users a where a.user_id = auth.uid())
) with check (
  exists (select 1 from public.admin_users a where a.user_id = auth.uid())
);

-- প্রথমে Supabase Authentication থেকে নিজের admin user তৈরি করুন।
-- এরপর তার User UID বসিয়ে নিচের লাইনটি আলাদা করে রান করুন:
-- insert into public.admin_users (user_id) values ('PASTE_AUTH_USER_UUID_HERE');
