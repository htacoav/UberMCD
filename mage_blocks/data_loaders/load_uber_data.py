import pandas as pd

if 'data_loader' not in globals():
    from mage_ai.data_preparation.decorators import data_loader


@data_loader
def load_data(*args, **kwargs):
    # pandas lee URLs directamente: no hace falta requests.
    url = 'https://storage.googleapis.com/uber-data-engineering-project/uber_data.csv'
    return pd.read_csv(url)
