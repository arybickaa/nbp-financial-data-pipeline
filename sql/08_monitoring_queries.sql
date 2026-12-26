-- NBP Financial Data Pipeline
-- Pipeline monitoring and data quality


-- 1. Processing execution history

SELECT *
FROM public.etl_logs
ORDER BY execution_time DESC, log_id DESC;


-- 2. Failed processing executions

SELECT
    process_name,
    execution_time,
    message
FROM public.etl_logs
WHERE status = 'FAILED'
ORDER BY execution_time DESC;


-- 3. Processing status summary

SELECT
    process_name,
    status,
    COUNT(*) AS total_executions
FROM public.etl_logs
GROUP BY process_name, status;


-- 4. Exchange rate data freshness

SELECT
    currency_code,
    MAX(exchange_date) AS latest_available_date,
    CURRENT_DATE - MAX(exchange_date) AS days_since_update
FROM public.exchange_rates
GROUP BY currency_code;


-- 5. Invalid exchange rate records

SELECT *
FROM public.exchange_rates
WHERE exchange_rate <= 0
   OR exchange_date > CURRENT_DATE;


-- 6. Scheduled processing jobs

SELECT
    jobid,
    jobname,
    schedule,
    command,
    database,
    active
FROM cron.job;


-- 7. Scheduled job execution history

SELECT
    jobid,
    status,
    start_time,
    end_time,
    end_time - start_time AS execution_duration,
    return_message
FROM cron.job_run_details
ORDER BY start_time DESC
LIMIT 20;