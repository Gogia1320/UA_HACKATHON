use UA_Data_Analysis;
-- How many flights have scheduled ground time close to or below the minimum turn mins?
SELECT
    COUNT(*) AS flights_close_to_or_below_min_turn
FROM
    flight_level
WHERE
    scheduled_ground_time_minutes <= minimum_turn_minutes;
