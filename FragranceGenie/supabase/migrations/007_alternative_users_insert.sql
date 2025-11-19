-- Alternative approach: Use a database function to insert user profile
-- This bypasses RLS because functions run with definer privileges
-- But we'll keep the RLS policy as a backup

CREATE OR REPLACE FUNCTION public.create_user_profile(user_id UUID, user_email TEXT)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
    INSERT INTO public.users (id, email, created_at)
    VALUES (user_id, user_email, NOW())
    ON CONFLICT (id) DO NOTHING;
END;
$$;

-- Grant execute permission to authenticated users
GRANT EXECUTE ON FUNCTION public.create_user_profile TO authenticated;

