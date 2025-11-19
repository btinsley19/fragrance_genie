-- Allow anonymous/public users to read fragrances
-- This is needed for guest mode where users can take quiz without authentication

-- Add policy to allow public reads of fragrances
CREATE POLICY "Fragrances are viewable by everyone"
    ON public.fragrances
    FOR SELECT
    USING (true);

-- Note: The existing authenticated policy will still work for authenticated users
-- This policy allows both authenticated and anonymous users to read fragrances

