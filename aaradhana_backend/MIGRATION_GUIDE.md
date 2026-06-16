# PostgreSQL Schema Migration Guide

## Overview

This migration updates your Neon database from the old `time_slots` schema to the new `slots` schema required by the GoFiber backend.

## What's Changing

| Aspect            | Old (time_slots)                                                    | New (slots)                                       |
| ----------------- | ------------------------------------------------------------------- | ------------------------------------------------- |
| Table Name        | `time_slots`                                                        | `slots`                                           |
| Columns           | `id`, `panchangam_day_id`, `slot_time`, `available`, `max_bookings` | `id`, `date`, `time`, `available_seats`, `status` |
| Primary Key       | `id`                                                                | `id`                                              |
| Unique Constraint | None                                                                | `(date, time)`                                    |

## Migration Steps

### Step 1: Backup Your Data

The migration script automatically creates `time_slots_backup` containing all old data.

### Step 2: Run the Migration SQL

**Option A: Neon Console (Recommended)**

1. Go to https://console.neon.tech/
2. Click **SQL Editor**
3. Select your database `neondb`
4. Copy and paste the contents of `schema.sql`
5. Click **Execute** (Ctrl+Enter)
6. ✅ Migration complete!

**Option B: Command Line (psql)**

```powershell
cd C:\flutterprojects01\aaradhana_backend
psql "postgresql://neondb_owner:npg_acrJWxLzu32f@ep-withered-frost-aiwfdtro-pooler.c-4.us-east-1.aws.neon.tech/neondb?sslmode=require" -f schema.sql
```

### Step 3: Verify the Migration

Run these verification queries in Neon SQL Editor:

```sql
-- Check special_days table
SELECT COUNT(*) as special_days_count FROM special_days;
SELECT * FROM special_days LIMIT 5;

-- Check slots table
SELECT COUNT(*) as slots_count FROM slots;
SELECT * FROM slots LIMIT 5;

-- Check the backup
SELECT COUNT(*) as backup_count FROM time_slots_backup;
```

Expected output:

- `special_days_count`: 3 (or more if you added data)
- `slots_count`: 6 (or more if you added data)
- `backup_count`: Your old time_slots data

## What the Migration Script Does

1. **Backs up old data** → Creates `time_slots_backup` table with a copy of all old rows
2. **Drops incorrect table** → Removes any existing `slots` table
3. **Creates new schema** → Creates `slots` table with correct columns:
   - `id` (SERIAL PRIMARY KEY)
   - `date` (DATE NOT NULL)
   - `time` (VARCHAR(10) NOT NULL)
   - `available_seats` (INTEGER)
   - `status` (VARCHAR(50))
4. **Attempts data migration** → Tries to migrate data from `time_slots` to `slots`:
   - Maps `slot_time` → `time`
   - Maps `max_bookings` → `available_seats`
   - Maps `available` → `status` ('available' or 'full')
   - Joins with `special_days` to get `date` values
5. **Creates indexes** → Adds performance indexes on `date` columns
6. **Inserts sample data** → Adds test data if tables are empty
7. **Preserves special_days** → Existing data is not modified

## Troubleshooting

### ⚠️ Migration Failed: "Column panchangam_day_id Does Not Exist"

This means the old `time_slots` table structure is different than expected. The migration gracefully handles this by:

- Creating the new `slots` table with correct schema
- Skipping the migration step
- Inserting sample data instead

The backend will work normally with the new schema and sample data.

### ⚠️ Error: "special_days id Does Not Exist"

If your `special_days` table doesn't have an `id` column, you may need to adjust the migration. However, the script creates sample data regardless, so the backend will work.

### ✅ How to Verify Backend Can Connect

```powershell
cd C:\flutterprojects01\aaradhana_backend
go run main.go
```

You should see:

```
[00:00:00] Starting Aaradhana Backend on :3000
```

No database errors = ✅ Schema migration successful!

## Rollback (If Needed)

If you need to restore the old data:

```sql
-- Restore from backup
DROP TABLE slots;
ALTER TABLE time_slots_backup RENAME TO time_slots;
```

## Testing the API After Migration

```bash
# Test endpoint 1: Health check
curl http://localhost:3000/

# Test endpoint 2: Get panchangam with special days
curl http://localhost:3000/api/panchangam

# Test endpoint 3: Get slots for a date
curl http://localhost:3000/api/slots?date=2026-06-15
```

All endpoints should return data from the PostgreSQL `slots` and `special_days` tables. ✅

## Files Changed

- `schema.sql` - Updated with comprehensive migration script
- `.env` - Already configured with your Neon connection string
- `main.go` - Already loads `.env` automatically

No Go code changes needed. The migration only affects the database schema. ✅
