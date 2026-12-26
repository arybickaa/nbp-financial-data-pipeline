-- NBP Financial Data Pipeline
-- Stored procedures


-- 1. Data quality validation

CREATE OR REPLACE PROCEDURE public.validate_exchange_rates()
LANGUAGE plpgsql
AS $procedure$

DECLARE
    invalid_records INTEGER;
    total_records INTEGER;

BEGIN
    SELECT COUNT(*)
    INTO total_records
    FROM exchange_rates;

    SELECT COUNT(*)
    INTO invalid_records
    FROM exchange_rates
    WHERE exchange_rate <= 0
       OR exchange_date > CURRENT_DATE;

    IF total_records = 0 THEN

        INSERT INTO etl_logs (process_name, status, message)
        VALUES ('Data Quality', 'FAILED', 'No records found');

    ELSIF invalid_records > 0 THEN

        INSERT INTO etl_logs (process_name, status, message)
        VALUES (
            'Data Quality',
            'FAILED',
            'Invalid records: ' || invalid_records
        );

    ELSE

        INSERT INTO etl_logs (process_name, status, message)
        VALUES (
            'Data Quality',
            'SUCCESS',
            'Validated records: ' || total_records
        );

    END IF;

END;

$procedure$;


-- 2. Monthly summary refresh

CREATE OR REPLACE PROCEDURE public.refresh_monthly_summary()
LANGUAGE plpgsql
AS $procedure$

BEGIN
    REFRESH MATERIALIZED VIEW monthly_rates_mv;
END;

$procedure$;


-- 3. Daily processing

CREATE OR REPLACE PROCEDURE public.run_daily_processing()
LANGUAGE plpgsql
AS $procedure$

DECLARE
    validation_status VARCHAR(20);

BEGIN
    CALL validate_exchange_rates();

    SELECT status
    INTO validation_status
    FROM etl_logs
    WHERE process_name = 'Data Quality'
    ORDER BY log_id DESC
    LIMIT 1;

    IF validation_status IS DISTINCT FROM 'SUCCESS' THEN

        INSERT INTO etl_logs (process_name, status, message)
        VALUES (
            'Daily Processing',
            'FAILED',
            'Data quality validation failed'
        );

        RETURN;

    END IF;

    CALL refresh_monthly_summary();

    INSERT INTO etl_logs (process_name, status, message)
    VALUES (
        'Daily Processing',
        'SUCCESS',
        'Daily processing completed'
    );

END;

$procedure$;