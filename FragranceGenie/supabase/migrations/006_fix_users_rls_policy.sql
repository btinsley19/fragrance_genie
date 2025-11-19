-- Fix RLS policy for users table to allow users to insert their own profile
-- This is needed when users sign up

-- Policy: Users can insert their own profile
CREATE POLICY "Users can insert own profile"
    ON public.users
    FOR INSERT
    WITH CHECK (auth.uid() = id);

