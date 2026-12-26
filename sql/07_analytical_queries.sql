-- NBP Financial Data Pipeline
-- Financial data analysis


-- 1. Historical exchange rates with currency reference data

SELECT
    e.currency_code,
    c.currency_name,
    e.exchange_date,
    e.exchange_rate
FROM public.exchange_rates e
INNER JOIN public.currencies c
    ON e.currency_code = c.currency_code
ORDER BY e.exchange_date DESC, e.currency_code;


-- 2. Historical data coverage by currency

SELECT
    c.currency_code,
    c.currency_name,
    COUNT(e.exchange_date) AS total_records,
    MIN(e.exchange_date) AS first_available_date,
    MAX(e.exchange_date) AS latest_available_date
FROM public.currencies c
LEFT JOIN public.exchange_rates e
    ON c.currency_code = e.currency_code
GROUP BY c.currency_code, c.currency_name;


-- 3. Identifying currencies without exchange rate data

SELECT
    c.currency_code,
    c.currency_name
FROM public.currencies c
LEFT JOIN public.exchange_rates e
    ON c.currency_code = e.currency_code
WHERE e.currency_code IS NULL;


-- 4. Monthly exchange rate statistics

SELECT
    currency_code,
    month,
    total_records,
    avg_rate,
    min_rate,
    max_rate
FROM public.monthly_rates_mv
ORDER BY month DESC, currency_code;


-- 5. Daily EUR and USD exchange rate comparison

SELECT
    eur.exchange_date,
    eur.exchange_rate AS eur_pln,
    usd.exchange_rate AS usd_pln,
    ROUND(
        eur.exchange_rate / NULLIF(usd.exchange_rate, 0),
        4
    ) AS eur_usd
FROM public.exchange_rates eur
INNER JOIN public.exchange_rates usd
    ON eur.exchange_date = usd.exchange_date
WHERE eur.currency_code = 'EUR'
  AND usd.currency_code = 'USD'
ORDER BY eur.exchange_date DESC;


-- 6. Identifying exchange rates above historical averages

WITH currency_averages AS (
    SELECT
        currency_code,
        AVG(exchange_rate) AS avg_rate
    FROM public.exchange_rates
    GROUP BY currency_code
)
SELECT
    e.currency_code,
    e.exchange_date,
    e.exchange_rate,
    ROUND(a.avg_rate, 4) AS historical_avg,
    ROUND(e.exchange_rate - a.avg_rate, 4) AS difference
FROM public.exchange_rates e
JOIN currency_averages a
    ON e.currency_code = a.currency_code
WHERE e.exchange_rate > a.avg_rate
ORDER BY e.exchange_date DESC;


-- 7. Daily exchange rate percentage changes

WITH daily_rates AS (
    SELECT
        currency_code,
        exchange_date,
        exchange_rate,
        LAG(exchange_rate) OVER (
            PARTITION BY currency_code
            ORDER BY exchange_date
        ) AS previous_rate
    FROM public.exchange_rates
)
SELECT
    currency_code,
    exchange_date,
    exchange_rate,
    previous_rate,
    ROUND(
        (exchange_rate - previous_rate)
        / NULLIF(previous_rate, 0) * 100,
        4
    ) AS percentage_change
FROM daily_rates
ORDER BY exchange_date DESC, currency_code;