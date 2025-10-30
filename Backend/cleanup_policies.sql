-- Cleanup existing policies script (Safe Version)
-- This script safely cleans up existing policies, triggers, and functions
-- It checks if tables exist before trying to drop triggers

-- Drop all existing policies (only if tables exist)
DO $$
BEGIN
  -- Drop policies for users table
  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'users') THEN
    DROP POLICY IF EXISTS "Users can view their own profile" ON users;
    DROP POLICY IF EXISTS "Users can update their own profile" ON users;
  END IF;

  -- Drop policies for expenses table
  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'expenses') THEN
    DROP POLICY IF EXISTS "Users can view their own expenses" ON expenses;
    DROP POLICY IF EXISTS "Users can create expenses" ON expenses;
    DROP POLICY IF EXISTS "Users can update their own expenses" ON expenses;
    DROP POLICY IF EXISTS "Users can delete their own expenses" ON expenses;
  END IF;

  -- Drop policies for expense_participants table
  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'expense_participants') THEN
    DROP POLICY IF EXISTS "Users can view expense participants for their expenses" ON expense_participants;
    DROP POLICY IF EXISTS "Users can create expense participants" ON expense_participants;
    DROP POLICY IF EXISTS "Users can update expense participants for their expenses" ON expense_participants;
    DROP POLICY IF EXISTS "Users can delete expense participants for their expenses" ON expense_participants;
  END IF;

  -- Drop policies for groups table
  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'groups') THEN
    DROP POLICY IF EXISTS "Users can view groups they belong to" ON groups;
    DROP POLICY IF EXISTS "Users can create groups" ON groups;
    DROP POLICY IF EXISTS "Users can update groups they created" ON groups;
    DROP POLICY IF EXISTS "Users can delete groups they created" ON groups;
  END IF;

  -- Drop policies for group_members table
  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'group_members') THEN
    DROP POLICY IF EXISTS "Users can view group members for their groups" ON group_members;
    DROP POLICY IF EXISTS "Users can add group members to their groups" ON group_members;
    DROP POLICY IF EXISTS "Users can remove group members from their groups" ON group_members;
  END IF;

  -- Drop policies for friendships table
  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'friendships') THEN
    DROP POLICY IF EXISTS "Users can view their friendships" ON friendships;
    DROP POLICY IF EXISTS "Users can create friendships" ON friendships;
    DROP POLICY IF EXISTS "Users can update their friendships" ON friendships;
    DROP POLICY IF EXISTS "Users can delete their friendships" ON friendships;
  END IF;

  -- Drop policies for friend_requests table
  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'friend_requests') THEN
    DROP POLICY IF EXISTS "Users can view friend requests they sent or received" ON friend_requests;
    DROP POLICY IF EXISTS "Users can create friend requests" ON friend_requests;
    DROP POLICY IF EXISTS "Users can update friend requests they received" ON friend_requests;
    DROP POLICY IF EXISTS "Users can delete friend requests they sent" ON friend_requests;
  END IF;

  -- Drop policies for activities table
  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'activities') THEN
    DROP POLICY IF EXISTS "Users can view their own activities" ON activities;
    DROP POLICY IF EXISTS "Users can create activities" ON activities;
  END IF;
END $$;

-- Drop triggers (only if tables exist)
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'users') THEN
    DROP TRIGGER IF EXISTS update_users_updated_at ON users;
  END IF;

  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'expenses') THEN
    DROP TRIGGER IF EXISTS update_expenses_updated_at ON expenses;
  END IF;

  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'groups') THEN
    DROP TRIGGER IF EXISTS update_groups_updated_at ON groups;
  END IF;

  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'friendships') THEN
    DROP TRIGGER IF EXISTS update_friendships_updated_at ON friendships;
  END IF;

  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'friend_requests') THEN
    DROP TRIGGER IF EXISTS update_friend_requests_updated_at ON friend_requests;
  END IF;

  -- Drop auth triggers (these should always exist)
  DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
  DROP TRIGGER IF EXISTS on_auth_user_updated ON auth.users;
END $$;

-- Drop functions
DROP FUNCTION IF EXISTS update_updated_at_column();
DROP FUNCTION IF EXISTS public.handle_new_user();
DROP FUNCTION IF EXISTS public.handle_user_update();

SELECT 'All policies, triggers, and functions have been cleaned up safely.' as message;
