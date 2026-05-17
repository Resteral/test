import { createClient } from '@supabase/supabase-js'

const supabaseUrl = 'https://gtzvwtjiazqphlhdiuz.supabase.co'
const supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imd0enZ3dGppYXp6cXBobGhkaXV6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzg4ODg4NjksImV4cCI6MjA5NDQ2NDg2OX0.1Zo-j8ZNHze63AdvF3M5q6s78aziQi5r2u2tYC-P4tY'

const supabase = createClient(supabaseUrl, supabaseAnonKey)

async function setup() {
  await supabase.from('server_status').upsert({ id: 1, players_online: 0, uptime: 'Just Started' });
  await supabase.from('puzzles').insert({ puzzle_name: 'Ghost Protocol', current_stage: 1, max_stages: 5, stability: 100 });
  await supabase.from('puzzles').insert({ puzzle_name: 'Alchemical Tear', current_stage: 2, max_stages: 4, stability: 60 });
  console.log('Database initialized with default game records!');
}
setup();
