from etl.extract import extract_currency
from etl.transform import transform_currency
from etl.load import load_to_postgres


def run_pipeline():

    print("Starting pipeline")

    usd_df = extract_currency("USD")
    eur_df = extract_currency("EUR")

    print("Starting transformation")

    usd_df = transform_currency(usd_df)
    eur_df = transform_currency(eur_df)

    print("Loading to postgres")

    load_to_postgres(usd_df)
    load_to_postgres(eur_df)

    print("ETL pipeline completed")


if __name__ == "__main__":
    run_pipeline()