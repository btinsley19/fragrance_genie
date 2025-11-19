-- Create user_saved_fragrances table
-- Tracks which fragrances users have bookmarked/saved

CREATE TABLE IF NOT EXISTS public.user_saved_fragrances (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    fragrance_id UUID NOT NULL REFERENCES public.fragrances(id) ON DELETE CASCADE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(user_id, fragrance_id) -- Prevent duplicate saves
);

-- Enable Row Level Security
ALTER TABLE public.user_saved_fragrances ENABLE ROW LEVEL SECURITY;

-- Policy: Users can view their own saved fragrances
CREATE POLICY "Users can view own saved fragrances"
    ON public.user_saved_fragrances
    FOR SELECT
    USING (auth.uid() = user_id);

-- Policy: Users can insert their own saved fragrances
CREATE POLICY "Users can save fragrances"
    ON public.user_saved_fragrances
    FOR INSERT
    WITH CHECK (auth.uid() = user_id);

-- Policy: Users can delete their own saved fragrances
CREATE POLICY "Users can unsave fragrances"
    ON public.user_saved_fragrances
    FOR DELETE
    USING (auth.uid() = user_id);

-- Indexes for common queries
CREATE INDEX IF NOT EXISTS idx_saved_fragrances_user_id ON public.user_saved_fragrances(user_id);
CREATE INDEX IF NOT EXISTS idx_saved_fragrances_fragrance_id ON public.user_saved_fragrances(fragrance_id);
CREATE INDEX IF NOT EXISTS idx_saved_fragrances_created_at ON public.user_saved_fragrances(created_at DESC);

