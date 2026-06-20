-- =====================================================================
-- Tabla analítica final en BigQuery.
-- Une la fact_table con todas las dimensiones -> tabla "plana" para Looker.
-- Ejecútala en el editor de BigQuery DESPUÉS de que el pipeline de Mage
-- cargue las 8 tablas. Reemplaza `your-project-id` por tu ID real.
-- =====================================================================

CREATE OR REPLACE TABLE `your-project-id.uber_data_engineering.tbl_analytics` AS (
  SELECT
    f.trip_id,
    f.VendorID,
    d.tpep_pickup_datetime,
    d.tpep_dropoff_datetime,
    p.passenger_count,
    t.trip_distance,
    r.rate_code_name,
    pu.pickup_latitude,
    pu.pickup_longitude,
    dl.dropoff_latitude,
    dl.dropoff_longitude,
    pay.payment_type_name,
    f.fare_amount,
    f.extra,
    f.mta_tax,
    f.tip_amount,
    f.tolls_amount,
    f.improvement_surcharge,
    f.total_amount
  FROM `your-project-id.uber_data_engineering.fact_table` f
  JOIN `your-project-id.uber_data_engineering.datetime_dim`         d   ON f.datetime_id         = d.datetime_id
  JOIN `your-project-id.uber_data_engineering.passenger_count_dim`  p   ON f.passenger_count_id  = p.passenger_count_id
  JOIN `your-project-id.uber_data_engineering.trip_distance_dim`    t   ON f.trip_distance_id    = t.trip_distance_id
  JOIN `your-project-id.uber_data_engineering.rate_code_dim`        r   ON f.rate_code_id        = r.rate_code_id
  JOIN `your-project-id.uber_data_engineering.pickup_location_dim`  pu  ON f.pickup_location_id  = pu.pickup_location_id
  JOIN `your-project-id.uber_data_engineering.dropoff_location_dim` dl  ON f.dropoff_location_id = dl.dropoff_location_id
  JOIN `your-project-id.uber_data_engineering.payment_type_dim`     pay ON f.payment_type_id     = pay.payment_type_id
);
