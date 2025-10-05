use UA_Data_Analysis;
-- How do passenger loads compare across flights, and do higher loads correlate with operational difficulty?

WITH passenger_loads AS (
    SELECT
        f.company_id,
        f.flight_number,
        f.scheduled_departure_date_local,
        f.total_seats,
        SUM(p.total_pax) AS total_passengers,
        SUM(p.total_pax) * 1.0 / f.total_seats AS load_factor
    FROM flight_level f
    JOIN pnr_flight p
      ON f.company_id = p.company_id
     AND f.flight_number = p.flight_number
     AND f.scheduled_departure_date_local = p.scheduled_departure_date_local
    GROUP BY f.company_id, f.flight_number, f.scheduled_departure_date_local, f.total_seats
)

, operational_metrics AS (
    SELECT
        company_id,
        flight_number,
        scheduled_departure_date_local,
        TIMESTAMPDIFF(MINUTE, scheduled_departure_datetime_local, actual_departure_datetime_local) AS dep_delay_min,
        TIMESTAMPDIFF(MINUTE, scheduled_arrival_datetime_local, actual_arrival_datetime_local) AS arr_delay_min,
        actual_ground_time_minutes,
        scheduled_ground_time_minutes,
        minimum_turn_minutes
    FROM flight_level
)
SELECT
    p.company_id,
    p.flight_number,
    p.scheduled_departure_date_local,
    p.total_passengers,
    p.total_seats,
    p.load_factor,
    o.dep_delay_min,
    o.arr_delay_min,
    (o.actual_ground_time_minutes - o.minimum_turn_minutes) AS ground_buffer,
    CASE WHEN o.actual_ground_time_minutes < o.minimum_turn_minutes THEN 1 ELSE 0 END AS below_min_turn
FROM passenger_loads p
JOIN operational_metrics o
  ON p.company_id = o.company_id
 AND p.flight_number = o.flight_number
 AND p.scheduled_departure_date_local = o.scheduled_departure_date_local;
