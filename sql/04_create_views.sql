-- NBP Financial Data Pipeline
-- Monthly exchange rate summary

CREATE OR REPLACE VIEW public.monthly_exchange_summary AS
SELECT
    e.currency_code,
    c.currency_name,
    DATE_TRUNC('month', e.exchange_date::timestamp with time zone)::date AS month,
    COUNT(*) AS total_records,
    ROUND(AVG(e.exchange_rate), 4) AS avg_rate,
    MIN(e.exchange_rate) AS min_rate,
    MAX(e.exchange_rate) AS max_rate
FROM public.exchange_rates e
JOIN public.currencies c
    ON e.currency_code = c.currency_code
GROUP BY
    e.currency_code,
    c.currency_name,
    DATE_TRUNC('month', e.exchange_date::timestamp with time zone);