import pandas as pd

if 'data_loader' not in globals():
    from mage_ai.data_preparation.decorators import data_loader
if 'test' not in globals():
    from mage_ai.data_preparation.decorators import test


@data_loader
def load_data(*args, **kwargs):
    """
    Carga el CSV de Uber (NYC TLC). pandas lee URLs directamente.
    Si subes el CSV a tu bucket de Google Cloud Storage, reemplaza esta URL
    por la de tu bucket (https://storage.googleapis.com/TU_BUCKET/uber_data.csv).
    """
    url = 'https://raw.githubusercontent.com/darshilparmar/uber-etl-pipeline-data-engineering-project/main/data/uber_data.csv'
    return pd.read_csv(url)


@test
def test_output(output, *args) -> None:
    assert output is not None, 'The output is undefined'
