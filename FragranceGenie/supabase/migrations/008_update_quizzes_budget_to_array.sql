-- Update quizzes table to allow multiple budget selections or no selection
-- Change budget from INTEGER to INTEGER[] (array) and make it nullable

-- First, drop the existing check constraint
ALTER TABLE public.quizzes
    DROP CONSTRAINT IF EXISTS quizzes_budget_check;

-- Change the column type and make it nullable
ALTER TABLE public.quizzes
    ALTER COLUMN budget DROP NOT NULL,
    ALTER COLUMN budget TYPE INTEGER[] USING CASE 
        WHEN budget IS NULL THEN NULL 
        ELSE ARRAY[budget] 
    END;

-- Add check constraint to ensure budget values are valid (1, 2, or 3) if provided
ALTER TABLE public.quizzes
    ADD CONSTRAINT check_budget_values 
    CHECK (budget IS NULL OR 
           (budget <@ ARRAY[1, 2, 3]::INTEGER[]));

