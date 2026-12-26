import pandas as pd
import requests

BASE_URL = "https://api.nbp.pl/api"

def extract_currency(code, days=250):
    url = f"{BASE_URL}/exchangerates/rates/A/{code}/last/{days}"
    response = requests.get(url, timeout=30)
    response.raise_for_status()

    data = response.json()
    currency_df = pd.json_normalize(
        data,
        record_path = "rates",
        meta=["table","currency", "code"]
    )

    return currency_df

if __name__ == "__main__":
    print(extract_currency("USD"))
    print(extract_currency("EUR"))


