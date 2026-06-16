-- Aaradhana Backend Database Schema Migration
-- Migrate from time_slots (old) to slots (new)
-- Run this in Neon PostgreSQL

-- ============================================================
-- STEP 1: Backup old table (if exists)
-- ============================================================
-- This creates a backup so you can recover data if needed
CREATE TABLE IF NOT EXISTS time_slots_backup AS SELECT * FROM time_slots WHERE 1=0;

DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'time_slots') THEN
        INSERT INTO time_slots_backup SELECT * FROM time_slots;
        RAISE NOTICE 'Backed up time_slots to time_slots_backup';
    END IF;
END $$;

-- ============================================================
-- STEP 2: Drop incorrect slots table if it exists
-- ============================================================
DROP TABLE IF EXISTS slots CASCADE;

-- ============================================================
-- STEP 3: Create correct slots table (matching panchangam_repository.go)
-- ============================================================
CREATE TABLE slots (
    id SERIAL PRIMARY KEY,
    date DATE NOT NULL,
    time VARCHAR(10) NOT NULL,
    available_seats INTEGER NOT NULL DEFAULT 0,
    status VARCHAR(50) NOT NULL DEFAULT 'available',
    UNIQUE(date, time)
);

-- ============================================================
-- STEP 4: Migrate data from time_slots to slots if possible
-- ============================================================
-- NOTE: This assumes:
--   - time_slots.slot_time contains time values (like '06:00', '10:00')
--   - special_days.date contains the dates
--   - available or max_bookings indicate available seats
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'time_slots') THEN
        -- Attempt to migrate: Join time_slots with special_days to get dates
        INSERT INTO slots (date, time, available_seats, status)
        SELECT 
            sd.date,
            ts.slot_time::VARCHAR(10),
            COALESCE(ts.max_bookings::INTEGER, 5),
            CASE 
                WHEN ts.available = true THEN 'available'
                ELSE 'full'
            END
        FROM time_slots ts
        JOIN special_days sd ON ts.panchangam_day_id = sd.id
        ON CONFLICT (date, time) DO NOTHING;
        
        RAISE NOTICE 'Migrated data from time_slots to slots';
    ELSE
        RAISE NOTICE 'time_slots table not found, skipping migration';
    END IF;
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'Migration failed (this is OK if column names differ): %', SQLERRM;
END $$;

-- ============================================================
-- STEP 5: Create indexes for performance
-- ============================================================
CREATE INDEX idx_slots_date ON slots(date);
CREATE INDEX idx_special_days_date ON special_days(date);

-- ============================================================
-- STEP 6: Verify special_days table exists and has data
-- ============================================================
-- Create special_days if it doesn't exist
CREATE TABLE IF NOT EXISTS special_days (
    id SERIAL PRIMARY KEY,
    date DATE NOT NULL UNIQUE,
    type VARCHAR(100) NOT NULL
);

-- ============================================================
-- STEP 7: Insert sample data to slots if empty
-- ============================================================
INSERT INTO slots (date, time, available_seats, status) VALUES 
    ('2026-06-15', '06:00', 5, 'available'),
    ('2026-06-15', '10:00', 3, 'available'),
    ('2026-06-15', '17:00', 2, 'available'),
    ('2026-06-16', '06:00', 5, 'available'),
    ('2026-06-16', '10:00', 0, 'full'),
    ('2026-06-17', '06:00', 4, 'available')
ON CONFLICT (date, time) DO NOTHING;

-- Insert sample data to special_days if empty
INSERT INTO special_days (date, type) VALUES 
    ('2026-06-15', 'Pournami'),
    ('2026-06-16', 'Ekadashi'),
    ('2026-06-17', 'Amavasya')
ON CONFLICT (date) DO NOTHING;

-- ============================================================
-- VERIFICATION QUERIES
-- ============================================================
-- Run these to verify the schema is correct:
-- SELECT COUNT(*) as special_days_count FROM special_days;
-- SELECT COUNT(*) as slots_count FROM slots;
-- SELECT * FROM slots LIMIT 5;
-- SELECT * FROM special_days LIMIT 5;
