-- NBP Financial Data Pipeline
-- Automated SQL processing using pg_cron

-- Enable pg_cron extension
CREATE EXTENSION IF NOT EXISTS pg_cron;

-- Schedule daily processing at 14:15
SELECT cron.schedule(
    'daily_processing',
    '15 14 * * *',
    'CALL public.run_daily_processing();'
);