-- Setup Storage Policies for quiz-results bucket
-- This allows users to upload and access their own quiz result images

-- Note: Storage policies are set up via SQL, but you can also configure them
-- in the Supabase Dashboard under Storage > quiz-results > Policies

-- Policy: Allow authenticated users to upload files to their own folder
-- File path format: {userId}/{quizId}.jpg
CREATE POLICY "Users can upload to own folder"
ON storage.objects
FOR INSERT
TO authenticated
WITH CHECK (
    bucket_id = 'quiz-results' AND
    (storage.foldername(name))[1] = auth.uid()::text
);

-- Policy: Allow authenticated users to read files from their own folder
CREATE POLICY "Users can read own files"
ON storage.objects
FOR SELECT
TO authenticated
USING (
    bucket_id = 'quiz-results' AND
    (storage.foldername(name))[1] = auth.uid()::text
);

-- Policy: Allow authenticated users to update files in their own folder
-- (In case we need to replace/update images)
CREATE POLICY "Users can update own files"
ON storage.objects
FOR UPDATE
TO authenticated
USING (
    bucket_id = 'quiz-results' AND
    (storage.foldername(name))[1] = auth.uid()::text
)
WITH CHECK (
    bucket_id = 'quiz-results' AND
    (storage.foldername(name))[1] = auth.uid()::text
);

-- Policy: Allow authenticated users to delete files from their own folder
CREATE POLICY "Users can delete own files"
ON storage.objects
FOR DELETE
TO authenticated
USING (
    bucket_id = 'quiz-results' AND
    (storage.foldername(name))[1] = auth.uid()::text
);

