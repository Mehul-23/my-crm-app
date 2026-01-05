# Supabase Setup Instructions

## Step 1: Create Supabase Project
1. Go to https://supabase.com
2. Sign up or login
3. Click "New Project"
4. Fill in:
   - Project name: `kini-automotives-crm`
   - Database password: (create a strong password)
   - Region: (choose closest to you)
5. Click "Create new project"

## Step 2: Create Database Tables

1. Go to your project dashboard
2. Click "SQL Editor" in the left sidebar
3. Copy and paste the following SQL:

```sql
-- Create customers table
CREATE TABLE customers (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  contact_number TEXT NOT NULL,
  address TEXT NOT NULL,
  branch TEXT NOT NULL,
  email TEXT NOT NULL,
  created_at TEXT NOT NULL
);

-- Create vehicles table
CREATE TABLE vehicles (
  id TEXT PRIMARY KEY,
  customer_id TEXT NOT NULL,
  car_model TEXT NOT NULL,
  register_number TEXT NOT NULL,
  service_selected TEXT NOT NULL,
  warranty TEXT NOT NULL,
  payment REAL NOT NULL,
  gst_number TEXT NOT NULL,
  bill_path TEXT,
  service_date TEXT,
  service_status INTEGER NOT NULL,
  created_at TEXT NOT NULL,
  CONSTRAINT fk_customer
    FOREIGN KEY (customer_id)
    REFERENCES customers(id)
    ON DELETE CASCADE
);

-- Create indexes for better performance
CREATE INDEX idx_vehicles_customer_id ON vehicles(customer_id);
CREATE INDEX idx_customers_created_at ON customers(created_at);
CREATE INDEX idx_vehicles_created_at ON vehicles(created_at);

-- Disable Row Level Security for admin app (allow all access)
ALTER TABLE customers DISABLE ROW LEVEL SECURITY;
ALTER TABLE vehicles DISABLE ROW LEVEL SECURITY;
```

4. Click "Run" to execute the SQL

## Step 3: Get API Credentials

1. Click "Settings" (gear icon) in the left sidebar
2. Click "API" under Project Settings
3. Copy the following values:
   - **Project URL** (example: https://xxxxx.supabase.co)
   - **anon public** key (under Project API keys)

## Step 4: Update Your App

1. Open `lib/config/supabase_config.dart`
2. Replace the placeholder values:

```dart
class SupabaseConfig {
  static const String supabaseUrl = 'YOUR_SUPABASE_URL'; // Paste Project URL here
  static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY'; // Paste anon key here
}
```

## Step 5: Enable Row Level Security (Optional but Recommended)

For production, you should enable RLS to secure your data:

1. Go to "Authentication" → "Policies"
2. Enable RLS for both tables
3. Create policies as needed (or start with public access for testing)

## Step 6: Run Your App

```bash
flutter pub get
flutter run
```

Your app is now connected to Supabase cloud database!

## Benefits You Get:
- ✅ Data stored in the cloud
- ✅ Automatic backups
- ✅ Access data from multiple devices
- ✅ Real-time sync capabilities
- ✅ Scalable infrastructure
- ✅ Free tier: 500MB database, 2GB bandwidth/month
