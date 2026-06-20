# Uber Data Analytics — Data Engineering Project (100% gratis, local)

Pipeline del dataset de viajes Uber (NYC TLC), **sin gastar dinero**: corre
todo en tu máquina con Docker. **Mage** orquesta y **SQLite** (incluido en
Python) hace de almacén. Sin Google Cloud, sin tarjeta de crédito.

```
CSV → Mage en Docker (loader → transformer → exporter) → SQLite (uber.db)
```

## Principios de diseño (lee esto antes de añadir nada)

1. ¿Esto necesita existir? → no: bórralo (YAGNI)
2. ¿Lo hace la stdlib? → úsala   ← por eso usamos **SQLite**, no BigQuery
3. ¿Función nativa de la plataforma? → úsala
4. ¿Dependencia ya instalada? → úsala
5. ¿Una línea? → una línea
6. Solo entonces: lo mínimo que funciona

## Archivos

```
UberMCD/
├── docker-compose.yml                    # arranca Mage (imagen oficial)
├── mage_blocks/
│   ├── data_loaders/load_uber_data.py    # 1. lee el CSV (pd.read_csv)
│   ├── transformers/transform_uber_data.py # 2. arma el star schema
│   └── data_exporters/export_to_sqlite.py  # 3. guarda en uber.db (stdlib)
├── sql/analytics_query.sql               # JOIN final -> tbl_analytics
└── requirements.txt
```

## Pasos

**1. Arranca Mage con Docker** — no instalas nada de Python:
```bash
cd /Users/hiroshitaco/Labs_MCD/UberMCD
docker compose up               # abre http://localhost:6789
```
La primera vez Mage crea la carpeta `uber_project/`. Copia los 3 archivos de
`mage_blocks/` dentro de `uber_project/` (en sus carpetas) o pégalos desde la UI.

**2. Construye el pipeline** — en la UI crea un pipeline batch con 3 bloques
encadenados: loader → transformer → exporter. Ejecútalos de arriba a abajo.
Al terminar tendrás un archivo `uber.db` con 8 tablas (7 dimensiones + hechos).

**3. Crea la tabla final** — desde tu terminal:
```bash
sqlite3 uber.db < sql/analytics_query.sql
```
Esto crea `tbl_analytics`, todo unido y listo para consultar/graficar.

**4. Explora / visualiza (gratis)** — varias opciones, elige una:
```bash
# Consulta rápida en terminal (sqlite3 ya viene en macOS)
sqlite3 uber.db "SELECT payment_type_name, ROUND(SUM(total_amount),2) AS ingreso
                 FROM tbl_analytics GROUP BY payment_type_name ORDER BY ingreso DESC;"

# Exportar a CSV para abrir en Excel / Google Sheets / Looker Studio (file upload, gratis)
sqlite3 -header -csv uber.db "SELECT * FROM tbl_analytics;" > tbl_analytics.csv
```

**5. Apagar** — `Ctrl+C` y luego `docker compose down`. Cero costo, todo queda
en tu disco (`uber.db`, ya ignorado por Git).

## Nota
Usa el CSV clásico de Darshil (URL en el data loader): trae
`pickup_latitude`/`pickup_longitude`. Los CSV nuevos del TLC usan `PULocationID`
y romperían el transformer.
