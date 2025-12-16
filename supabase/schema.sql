-- DEMO SCHEMA SETUP (FULL RESET)
-- This schema is designed for the client-side Facebook demo.
-- It will DROP existing tables and recreate them.

-- ==========================================
-- 1. RESET (Caution: Deletes all data)
-- ==========================================
drop table if exists user_goals;
drop table if exists garden_history;
drop table if exists profiles;

-- ==========================================
-- 2. CREATE TABLES
-- ==========================================

-- PROFILES
-- Stores user identity, current realm, assigned tree, and latest Facebook data
create table profiles (
  id text primary key, -- Facebook ID
  username text unique, -- Unique handle (e.g. @thor)
  assigned_model text, -- The 3D tree model file
  realm text, -- The Norse realm (e.g. Asgard)
  facebook_data jsonb, -- Full latest JSON blob from FB
  updated_at timestamp with time zone default timezone('utc'::text, now()) not null,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- GARDEN HISTORY
-- Stores daily snapshots of a user's Facebook data for "Time Travel"
create table garden_history (
  id uuid default gen_random_uuid() primary key,
  user_id text references profiles(id) not null,
  snapshot_date date not null,
  facebook_data jsonb, -- The FB data state on that day
  created_at timestamp with time zone default timezone('utc'::text, now()) not null,
  unique(user_id, snapshot_date) -- One snapshot per user per day
);

-- USER GOALS
-- Stores user-defined personal goals (e.g., "Reach 25 friends")
create table user_goals (
  id uuid default gen_random_uuid() primary key,
  user_id text references profiles(id) not null unique, -- One goal per user
  goal_type text not null check (goal_type in ('friends', 'photos', 'posts', 'albums', 'likes', 'videos')),
  target_value integer not null check (target_value > 0),
  created_at timestamp with time zone default timezone('utc'::text, now()) not null,
  updated_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- ==========================================
-- 3. ENABLE ROW LEVEL SECURITY (RLS)
-- ==========================================
alter table profiles enable row level security;
alter table garden_history enable row level security;
alter table user_goals enable row level security;

-- ==========================================
-- 4. POLICIES (PERMISSIVE FOR DEMO)
-- ==========================================

-- PROFILES POLICIES
create policy "Public profiles are viewable by everyone" 
  on profiles for select using (true);

create policy "Enable insert for anon (Demo)" 
  on profiles for insert with check (true);

create policy "Enable update for anon (Demo)" 
  on profiles for update using (true);

-- HISTORY POLICIES
create policy "Public history is viewable by everyone" 
  on garden_history for select using (true);

create policy "Enable insert for anon (Demo)" 
  on garden_history for insert with check (true);

create policy "Enable update for anon (Demo)" 
  on garden_history for update using (true);

-- GOALS POLICIES
create policy "Public goals are viewable by everyone" 
  on user_goals for select using (true);

create policy "Enable insert for anon (Demo)" 
  on user_goals for insert with check (true);

create policy "Enable update for anon (Demo)" 
  on user_goals for update using (true);

-- ==========================================
-- VERIFICATION QUERIES (Run these to check data)
-- ==========================================

-- 1. See all profiles
-- select * from profiles;

-- 2. Check usernames and realms
-- select id, username, realm, assigned_model from profiles;

-- 3. See all history snapshots
-- select * from garden_history order by snapshot_date desc;

-- 4. Check specific Facebook fields (JSON extraction)
-- select 
--   id, 
--   username,
--   facebook_data->>'name' as name, 
--   facebook_data->>'email' as email, 
--   jsonb_array_length(facebook_data->'additional_data'->'friends'->'data') as friend_count
-- from profiles;

-- 5. DETAILED INSPECTION: See all requested fields
-- select 
--   id,
--   username,
--   facebook_data->>'name' as name,
--   facebook_data->>'email' as email,
--   facebook_data->'additional_data'->'friends' as friends_full_data,
--   facebook_data->'additional_data'->'photos' as photos_full_data,
--   facebook_data->'additional_data'->'albums' as albums_full_data,
--   facebook_data->'additional_data'->'posts' as posts_full_data,
--   facebook_data->'additional_data'->'likes' as likes_full_data,
--   facebook_data->'additional_data'->'videos' as videos_full_data
-- from profiles;
