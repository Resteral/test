-- Ransom City Supabase Initialization Script
-- Run this in your Supabase SQL Editor

-- 1. Create Heists Table
CREATE TABLE IF NOT EXISTS public.heists (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    heist_type TEXT NOT NULL,
    leader TEXT NOT NULL,
    status TEXT DEFAULT 'planned' CHECK (status IN ('planned', 'active', 'completed', 'failed')),
    reward_pool BIGINT DEFAULT 0,
    planned_at TIMESTAMP WITH TIME ZONE
);

-- 2. Create Multiversal Puzzles Table
CREATE TABLE IF NOT EXISTS public.puzzles (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    puzzle_name TEXT NOT NULL,
    current_stage INTEGER DEFAULT 1,
    max_stages INTEGER NOT NULL,
    stability INTEGER DEFAULT 100,
    solved_by TEXT,
    last_update TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now())
);

-- 3. Create Storage Table (Sync for Stashes)
CREATE TABLE IF NOT EXISTS public.storage (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    owner_identifier TEXT NOT NULL,
    stash_name TEXT NOT NULL,
    items JSONB DEFAULT '[]'::jsonb,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now())
);

-- 4. Create Server Status Table
CREATE TABLE IF NOT EXISTS public.server_status (
    id INTEGER PRIMARY KEY DEFAULT 1,
    players_online INTEGER DEFAULT 0,
    active_events TEXT[] DEFAULT '{}',
    uptime TEXT,
    last_heartbeat TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now())
);

-- Enable Realtime for these tables
ALTER PUBLICATION supabase_realtime ADD TABLE heists;
ALTER PUBLICATION supabase_realtime ADD TABLE puzzles;
ALTER PUBLICATION supabase_realtime ADD TABLE server_status;
