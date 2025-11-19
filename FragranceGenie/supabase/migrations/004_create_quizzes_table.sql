-- Create quizzes table
-- Stores user quiz submissions and results

CREATE TABLE IF NOT EXISTS public.quizzes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    feelings TEXT[] NOT NULL DEFAULT '{}', -- Array of selected feelings
    scent_families TEXT[] NOT NULL DEFAULT '{}', -- Array of selected scent families
    budget INTEGER NOT NULL CHECK (budget IN (1, 2, 3)), -- 1 = $, 2 = $$, 3 = $$$
    generated_image_url TEXT, -- URL to shareable results image
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enable Row Level Security
ALTER TABLE public.quizzes ENABLE ROW LEVEL SECURITY;

-- Policy: Users can view their own quizzes
CREATE POLICY "Users can view own quizzes"
    ON public.quizzes
    FOR SELECT
    USING (auth.uid() = user_id);

-- Policy: Users can create their own quizzes
CREATE POLICY "Users can create quizzes"
    ON public.quizzes
    FOR INSERT
    WITH CHECK (auth.uid() = user_id);

-- Policy: Users can update their own quizzes (e.g., to add generated_image_url)
CREATE POLICY "Users can update own quizzes"
    ON public.quizzes
    FOR UPDATE
    USING (auth.uid() = user_id);

-- Indexes for common queries
CREATE INDEX IF NOT EXISTS idx_quizzes_user_id ON public.quizzes(user_id);
CREATE INDEX IF NOT EXISTS idx_quizzes_created_at ON public.quizzes(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_quizzes_user_latest ON public.quizzes(user_id, created_at DESC); -- For getting latest quiz per user

