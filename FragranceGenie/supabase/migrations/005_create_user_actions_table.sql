-- Create user_actions table
-- Tracks user interactions for trending calculations and analytics

CREATE TABLE IF NOT EXISTS public.user_actions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    fragrance_id UUID NOT NULL REFERENCES public.fragrances(id) ON DELETE CASCADE,
    action TEXT NOT NULL CHECK (action IN ('viewed', 'saved', 'quiz_completed')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enable Row Level Security
ALTER TABLE public.user_actions ENABLE ROW LEVEL SECURITY;

-- Policy: Users can view their own actions
CREATE POLICY "Users can view own actions"
    ON public.user_actions
    FOR SELECT
    USING (auth.uid() = user_id);

-- Policy: Users can insert their own actions
CREATE POLICY "Users can create actions"
    ON public.user_actions
    FOR INSERT
    WITH CHECK (auth.uid() = user_id);

-- Indexes for common queries
CREATE INDEX IF NOT EXISTS idx_user_actions_user_id ON public.user_actions(user_id);
CREATE INDEX IF NOT EXISTS idx_user_actions_fragrance_id ON public.user_actions(fragrance_id);
CREATE INDEX IF NOT EXISTS idx_user_actions_action ON public.user_actions(action);
CREATE INDEX IF NOT EXISTS idx_user_actions_created_at ON public.user_actions(created_at DESC);

-- Composite index for trending queries (most common query pattern)
CREATE INDEX IF NOT EXISTS idx_user_actions_trending ON public.user_actions(action, created_at DESC, fragrance_id);

-- Function to calculate trending fragrances
-- Returns top N fragrances by view/save count in the last X days
CREATE OR REPLACE FUNCTION get_trending_fragrances(
    days_back INTEGER DEFAULT 30,
    limit_count INTEGER DEFAULT 10,
    action_types TEXT[] DEFAULT ARRAY['viewed', 'saved']
)
RETURNS TABLE (
    fragrance_id UUID,
    fragrance_name TEXT,
    fragrance_brand TEXT,
    action_count BIGINT,
    fragrance_image_url TEXT
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        f.id AS fragrance_id,
        f.name AS fragrance_name,
        f.brand AS fragrance_brand,
        COUNT(ua.id) AS action_count,
        f.image_url AS fragrance_image_url
    FROM public.user_actions ua
    JOIN public.fragrances f ON ua.fragrance_id = f.id
    WHERE ua.action = ANY(action_types)
        AND ua.created_at >= NOW() - (days_back || ' days')::INTERVAL
    GROUP BY f.id, f.name, f.brand, f.image_url
    ORDER BY action_count DESC
    LIMIT limit_count;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Grant execute permission to authenticated users
GRANT EXECUTE ON FUNCTION get_trending_fragrances TO authenticated;

