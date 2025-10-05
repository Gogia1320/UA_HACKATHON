use UA_Data_Analysis;

WITH ssr_counts AS (
    SELECT
        p.flight_number,
        p.company_id,
        p.scheduled_departure_date_local,
        COUNT(r.special_service_request) AS total_ssr
    FROM flight_level p
    LEFT JOIN pnr_remark r
      ON p.flight_number = r.flight_number
     AND p.flight_number = r.flight_number
    GROUP BY p.company_id, p.flight_number, p.scheduled_departure_date_local
),

passenger_counts AS (
    SELECT
        company_id,
        flight_number,
        scheduled_departure_date_local,
        SUM(total_pax) AS total_passengers
    FROM pnr_flight
    GROUP BY company_id, flight_number, scheduled_departure_date_local
),

flight_stats AS (
    SELECT
        f.company_id,
        f.flight_number,
        f.scheduled_departure_date_local,
        f.total_seats,
        f.scheduled_departure_datetime_local,
        f.actual_departure_datetime_local,
        f.scheduled_arrival_datetime_local,
        f.actual_arrival_datetime_local,
        COALESCE(p.total_passengers, 0) AS total_passengers,
        COALESCE(s.total_ssr, 0) AS total_ssr
    FROM flight_level f
    LEFT JOIN passenger_counts p
      ON f.company_id = p.company_id
     AND f.flight_number = p.flight_number
     AND f.scheduled_departure_date_local = p.scheduled_departure_date_local
    LEFT JOIN ssr_counts s
      ON f.company_id = s.company_id
     AND f.flight_number = s.flight_number
     AND f.scheduled_departure_date_local = s.scheduled_departure_date_local
),

final AS (
    SELECT
        company_id,
        flight_number,
        scheduled_departure_date_local,
        total_passengers,
        total_ssr,
        total_seats,
        CASE 
            WHEN total_seats > 0 THEN total_passengers * 1.0 / total_seats 
            ELSE NULL 
        END AS load_factor,
        CASE 
            WHEN total_passengers > 0 THEN total_ssr * 1.0 / total_passengers 
            ELSE 0 
        END AS ssr_per_passenger,
        TIMESTAMPDIFF(MINUTE, scheduled_departure_datetime_local, actual_departure_datetime_local) AS dep_delay_min,
        TIMESTAMPDIFF(MINUTE, scheduled_arrival_datetime_local, actual_arrival_datetime_local) AS arr_delay_min
    FROM flight_stats
)
SELECT
    company_id,
    flight_number,
    scheduled_departure_date_local,
    load_factor,
    ssr_per_passenger,
    dep_delay_min,
    arr_delay_min
FROM final;
