import { createClient } from '@supabase/supabase-js'

const supabaseUrl = 'https://gtzvwtjiazqphlhdiuz.supabase.co'
const supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imd0enZ3dGppYXp6cXBobGhkaXV6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzg4ODg4NjksImV4cCI6MjA5NDQ2NDg2OX0.1Zo-j8ZNHze63AdvF3M5q6s78aziQi5r2u2tYC-P4tY'

export const supabase = createClient(supabaseUrl, supabaseAnonKey)
