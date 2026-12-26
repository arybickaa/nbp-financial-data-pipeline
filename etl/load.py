from sqlalchemy import create_engine, URL, text
import os

host = "localhost"
port = 5432
user = "postgres"
db_name = "nbp_financial"


def load_to_postgres(df):

    engine = create_engine(URL.create(
        "postgresql",
        username=user,
        password=os.environ["DB_PASSWORD"],
        host=host,
        port=port,
        database=db_name
    ))

    query = text("""
        INSERT INTO exchange_rates (
            currency_code,
            currency_name,
            exchange_date,
            exchange_rate
        )
        VALUES (
            :currency_code,
            :currency_name,
            :exchange_date,
            :exchange_rate
        )
        ON CONFLICT (currency_code, exchange_date)
        DO NOTHING
    """)

    with engine.begin() as conn:
        conn.execute(query, df.to_dict("records"))

    engine.dispose()

    print("Data loaded to postgres successfully")