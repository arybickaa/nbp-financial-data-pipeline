-- NBP Financial Data Pipeline
-- Initial reference data

INSERT INTO public.currencies (
    currency_code,
    currency_name
)
VALUES
    ('EUR', 'euro'),
    ('USD', 'dolar amerykański')
ON CONFLICT (currency_code)
DO NOTHING;