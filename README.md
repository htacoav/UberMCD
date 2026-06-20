# Uber Data Analytics — End-to-End Data Engineering Project

Pipeline del dataset de viajes Uber (NYC TLC), con la arquitectura **original**
del proyecto: **Mage** orquesta, **Google Cloud Storage + BigQuery** almacenan,
**Looker Studio** visualiza.

```
CSV (Uber TLC) → Mage (loader → transformer → exporter) → BigQuery → Looker Studio
   (Mage corre en Docker en tu máquina; BigQuery vive en Google Cloud)
```

## Modelo de datos (Star Schema)

`fact_table` (métricas: tarifas, propinas, totales) + 7 dimensiones:
`datetime_dim`, `passenger_count_dim`, `trip_distance_dim`, `rate_code_dim`,
`pickup_location_dim`, `dropoff_location_dim`, `payment_type_dim`.

## Estructura

```
UberMCD/
├── docker-compose.yml                 # levanta Mage
├── uber_project/                      # proyecto de Mage (lo lee la UI)
│   ├── data_loaders/load_uber_data.py
│   ├── transformers/transform_uber_data.py
│   ├── data_exporters/export_to_bigquery.py
│   ├── pipelines/uber_pipeline/       # el pipeline ya armado
│   └── io_config.yaml                 # aquí van tus credenciales GCP
├── sql/analytics_query.sql            # JOIN final -> tbl_analytics (BigQuery)
└── requirements.txt
```

---

# Pasos

## 1. Google Cloud
1. Crea un proyecto en https://console.cloud.google.com (anota su **Project ID**).
2. Habilita las APIs: **BigQuery** y **Cloud Storage**.

## 2. Cuenta de servicio (credenciales)
1. `IAM & Admin → Service Accounts → Create service account`.
2. Roles: **BigQuery Admin** + **Storage Admin**.
3. Crea una **llave JSON**, descárgala y **renómbrala `gcp-key.json`**.
4. Cópiala a la raíz de este proyecto (junto a `docker-compose.yml`).
   Ya está protegida por `.gitignore` — nunca se sube a Git.

## 3. (Opcional) Subir el CSV a Cloud Storage
- `Cloud Storage → Create bucket` y sube `uber_data.csv`.
- Luego, en `data_loaders/load_uber_data.py`, cambia la `url` por la de tu
  bucket. Si lo saltas, el loader usa el CSV público del repo de Darshil.

## 4. Crear el dataset en BigQuery
- En **BigQuery** crea un dataset llamado `uber_data_engineering`, región **US**.
- Debe coincidir con `DATASET` en `export_to_bigquery.py`.

## 5. Configurar el proyecto en el código
- En `uber_project/data_exporters/export_to_bigquery.py`, pon tu
  `PROJECT_ID = 'tu-project-id'`.
- En `uber_project/io_config.yaml`, deja
  `GOOGLE_SERVICE_ACC_KEY_FILEPATH: "/home/src/gcp-key.json"` (ya está así).

## 6. Levantar Mage y correr el pipeline
```bash
cd /Users/hiroshitaco/Labs_MCD/UberMCD
docker compose up                 # abre http://localhost:6789
```
- En la UI abre el pipeline **`uber_pipeline`**: verás los 3 bloques conectados
  (loader → transformer → exporter).
- Pulsa **Run pipeline** (o ejecuta cada bloque de arriba a abajo).
- Al terminar, en BigQuery aparecen **8 tablas** (7 dimensiones + fact_table).

## 7. Crear la tabla analítica final
- En el editor SQL de BigQuery abre `sql/analytics_query.sql`, reemplaza
  `your-project-id` por tu ID y ejecútalo → crea `tbl_analytics`.

## 8. Visualizar en Looker Studio
- https://lookerstudio.google.com → `Create → Report` → conector **BigQuery** →
  `tbl_analytics`. Arma gráficos (ingreso total, viajes por hora, mapa con
  lat/long, ingreso por tipo de pago).

## 9. Limpieza (evita cobros)
- Borra el dataset de BigQuery y el bucket cuando termines.
- `docker compose down` para apagar Mage.

---

## Costos
Mage corre local (gratis). BigQuery tiene **free tier**: 10 GB de
almacenamiento y 1 TB de consultas al mes gratis. Este dataset (~100k filas,
pocos MB) está muy por debajo, así que en la práctica no genera cobro —
Google solo pide registrar una tarjeta para activar la cuenta.

## Nota sobre el dataset
El CSV por defecto (repo de Darshil) trae `pickup_latitude`/`pickup_longitude`.
Los CSV nuevos del NYC TLC usan `PULocationID`/`DOLocationID` y romperían el
transformer; usa el CSV de este proyecto.
