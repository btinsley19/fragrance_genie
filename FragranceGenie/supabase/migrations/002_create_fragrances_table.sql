-- Create fragrances table
-- Stores curated fragrance data (~50 fragrances)

CREATE TABLE IF NOT EXISTS public.fragrances (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    brand TEXT NOT NULL,
    price_tier INTEGER NOT NULL CHECK (price_tier IN (1, 2, 3)), -- 1 = $, 2 = $$, 3 = $$$
    image_url TEXT NOT NULL,
    purchase_url TEXT,
    rating_value NUMERIC(3, 2), -- e.g., 1.42, max 9.99
    top_notes TEXT[] DEFAULT '{}', -- Array of top notes
    middle_notes TEXT[] DEFAULT '{}', -- Array of middle notes
    base_notes TEXT[] DEFAULT '{}', -- Array of base notes
    accord1 TEXT,
    accord2 TEXT,
    accord3 TEXT,
    accord4 TEXT,
    accord5 TEXT,
    description TEXT,
    gender TEXT, -- e.g., 'unisex', 'male', 'female'
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enable Row Level Security
ALTER TABLE public.fragrances ENABLE ROW LEVEL SECURITY;

-- Policy: All authenticated users can read fragrances
CREATE POLICY "Fragrances are viewable by authenticated users"
    ON public.fragrances
    FOR SELECT
    USING (auth.role() = 'authenticated');

-- Indexes for common queries
CREATE INDEX IF NOT EXISTS idx_fragrances_brand ON public.fragrances(brand);
CREATE INDEX IF NOT EXISTS idx_fragrances_price_tier ON public.fragrances(price_tier);
CREATE INDEX IF NOT EXISTS idx_fragrances_gender ON public.fragrances(gender);
CREATE INDEX IF NOT EXISTS idx_fragrances_rating ON public.fragrances(rating_value DESC);

-- Index for full-text search on name and brand
CREATE INDEX IF NOT EXISTS idx_fragrances_name_search ON public.fragrances USING gin(to_tsvector('english', name || ' ' || brand));

-- Index for array searches (accords)
CREATE INDEX IF NOT EXISTS idx_fragrances_accord1 ON public.fragrances(accord1);
CREATE INDEX IF NOT EXISTS idx_fragrances_accord2 ON public.fragrances(accord2);
CREATE INDEX IF NOT EXISTS idx_fragrances_accord3 ON public.fragrances(accord3);

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Trigger to automatically update updated_at
CREATE TRIGGER update_fragrances_updated_at
    BEFORE UPDATE ON public.fragrances
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

