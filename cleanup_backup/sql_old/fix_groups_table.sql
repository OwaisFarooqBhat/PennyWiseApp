-- Fix groups table schema
-- This script handles the case where groups table exists but has wrong schema

-- First, create the users table if it doesn't exist
CREATE TABLE IF NOT EXISTS users (
  id UUID REFERENCES auth.users(id) ON DELETE CASCADE PRIMARY KEY,
  email TEXT UNIQUE NOT NULL,
  first_name TEXT NOT NULL,
  last_name TEXT NOT NULL,
  full_name TEXT NOT NULL,
  phone TEXT,
  email_confirmed BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Check if groups table exists and has the correct schema
DO $$
BEGIN
  -- If groups table exists but doesn't have created_by column, add it
  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'groups') THEN
    -- Check if created_by column exists
    IF NOT EXISTS (
      SELECT 1 FROM information_schema.columns 
      WHERE table_name = 'groups' AND column_name = 'created_by'
    ) THEN
      -- Add the missing column (without foreign key constraint first)
      ALTER TABLE groups ADD COLUMN created_by UUID;
      
      -- Add the foreign key constraint after the column is created
      ALTER TABLE groups ADD CONSTRAINT fk_groups_created_by 
        FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE CASCADE;
      
      RAISE NOTICE 'Added created_by column to existing groups table';
    END IF;
    
    -- Check if created_at column exists
    IF NOT EXISTS (
      SELECT 1 FROM information_schema.columns 
      WHERE table_name = 'groups' AND column_name = 'created_at'
    ) THEN
      ALTER TABLE groups ADD COLUMN created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW();
      RAISE NOTICE 'Added created_at column to existing groups table';
    END IF;
    
    -- Check if updated_at column exists
    IF NOT EXISTS (
      SELECT 1 FROM information_schema.columns 
      WHERE table_name = 'groups' AND column_name = 'updated_at'
    ) THEN
      ALTER TABLE groups ADD COLUMN updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW();
      RAISE NOTICE 'Added updated_at column to existing groups table';
    END IF;
  END IF;
END $$;

SELECT 'Groups table schema has been fixed.' as message;
