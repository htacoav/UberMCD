-- =====================================================================
-- Tabla analítica final (SQLite) — une la fact_table con las dimensiones.
-- Ejecuta esto contra uber.db después de correr el pipeline de Mage:
--     sqlite3 uber.db < sql/analytics_query.sql
-- =====================================================================

DROP TABLE IF EXISTS tbl_analytics;

CREATE TABLE tbl_analytics AS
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
  f.tip_amount,
  f.tolls_amount,
  f.total_amount
FROM fact_table f
JOIN datetime_dim         d   ON f.datetime_id         = d.datetime_id
JOIN passenger_count_dim  p   ON f.passenger_count_id  = p.passenger_count_id
JOIN trip_distance_dim    t   ON f.trip_distance_id    = t.trip_distance_id
JOIN rate_code_dim        r   ON f.rate_code_id        = r.rate_code_id
JOIN pickup_location_dim  pu  ON f.pickup_location_id  = pu.pickup_location_id
JOIN dropoff_location_dim dl  ON f.dropoff_location_id = dl.dropoff_location_id
JOIN payment_type_dim     pay ON f.payment_type_id     = pay.payment_type_id;
