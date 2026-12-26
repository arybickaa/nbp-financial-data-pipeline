import pandas as pd

def transform_currency(currency_df):
    df = currency_df.copy()

    df = df.rename(columns={
        "no": "table_number",
        "effectiveDate": "exchange_date",
        "mid": "exchange_rate",
        "table": "table_type",
        "currency": "currency_name",
        "code": "currency_code"
    })

    df = df[[
        "currency_code",
        "currency_name",
        "exchange_date",
        "exchange_rate",
        "table_number",
        "table_type"
    ]]

    df["exchange_rate"] = df["exchange_rate"].astype(float)
    df["exchange_date"] = pd.to_datetime(df["exchange_date"])

    return df