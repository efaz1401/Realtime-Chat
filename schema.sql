-- ============================================================
-- Supabase Chat App — Schema Setup
-- Run this in: Supabase Dashboard → SQL Editor
-- ============================================================

-- 1. PROFILES TABLE
-- Mirrors auth.users so we can query user info from the client
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text not null,
  created_at timestamptz default now()
);

-- 2. TRIGGER: auto-create profile on signup
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer set search_path = public
as $$
begin
  insert into public.profiles (id, email)
  values (new.id, new.email);
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- 3. MESSAGES TABLE
create table if not exists public.messages (
  id uuid primary key default gen_random_uuid(),
  sender_id uuid not null references public.profiles(id) on delete cascade,
  receiver_id uuid not null references public.profiles(id) on delete cascade,
  content text not null,
  created_at timestamptz default now()
);

-- Index for fast conversation queries
create index if not exists messages_conversation_idx
  on public.messages (sender_id, receiver_id, created_at);

-- 4. ROW LEVEL SECURITY
alter table public.profiles enable row level security;
alter table public.messages enable row level security;

-- Profiles: users can read all profiles (needed for user list)
-- but only update their own
create policy "profiles: anyone logged in can read"
  on public.profiles for select
  using (auth.role() = 'authenticated');

create policy "profiles: users can update own"
  on public.profiles for update
  using (auth.uid() = id);

-- Messages: users can only see messages they sent or received
create policy "messages: read own conversations"
  on public.messages for select
  using (
    auth.uid() = sender_id or auth.uid() = receiver_id
  );

-- Messages: users can only insert messages as themselves
create policy "messages: insert as self"
  on public.messages for insert
  with check (auth.uid() = sender_id);

-- 5. ENABLE REALTIME on messages table
-- Option A: via SQL (run this)
alter publication supabase_realtime add table public.messages;

-- Option B: via Dashboard
-- Go to Database → Replication → Tables → toggle "messages" ON


-- ============================================================
-- DONE. After running this:
-- 1. Copy .env.example to .env.local and fill in your keys
-- 2. Run: npm install && npm run dev
-- ============================================================
