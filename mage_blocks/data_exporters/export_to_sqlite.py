import sqlite3
from pandas import DataFrame

if 'data_exporter' not in globals():
    from mage_ai.data_preparation.decorators import data_exporter


@data_exporter
def export_data(data, **kwargs) -> None:
    # sqlite3 viene en la stdlib: base de datos local, sin cuenta ni costo.
    conn = sqlite3.connect('/home/src/uber.db')
    for table_name, rows in data.items():
        DataFrame(rows).to_sql(table_name, conn, if_exists='replace', index=False)
    conn.close()
