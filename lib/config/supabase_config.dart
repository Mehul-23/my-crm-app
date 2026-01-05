class SupabaseConfig {
  // TODO: Replace with your Supabase project credentials
  // Get these from: https://app.supabase.com/project/_/settings/api
  
  // Your Project URL - looks correct! ✓
  static const String supabaseUrl = 'https://nnkmejtrhqedwuigwlig.supabase.co';
  
  // IMPORTANT: The anon key should be MUCH LONGER (200+ characters)
  // It should start with 'eyJ' and be a JWT token
  // Example format: eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdX...
  static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im5ua21lanRyaHFlZHd1aWd3bGlnIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njc0NDQyNTUsImV4cCI6MjA4MzAyMDI1NX0.VWOf9x2MkxQmQD0kr5vV5WY7ss3A9tyd6aEtg5n6hK8';
}
