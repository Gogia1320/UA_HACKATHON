create database UA_Data_Analysis;
use UA_Data_Analysis;

-- What is the average delay and what percentage of flights depart later than scheduled? 
SELECT 
    AVG(TIMESTAMPDIFF(MINUTE, scheduled_departure_datetime_local, actual_departure_datetime_local)) AS avg_delay_minutes
FROM flight_level
WHERE actual_departure_datetime_local IS NOT NULL;

SELECT 
    (SUM(CASE 
            WHEN actual_departure_datetime_local > scheduled_departure_datetime_local THEN 1 
            ELSE 0 
        END) * 100.0 / COUNT(*)) AS pct_late_departures
FROM flight_level
WHERE actual_departure_datetime_local IS NOT NULL;