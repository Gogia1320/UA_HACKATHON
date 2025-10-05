use UA_Data_Analysis;
-- What is the average ratio of transfer bags vs. checked bags across flights?
show COLUMNS FROM bag_level;

SELECT
    AVG(flight_ratio) AS average_transfer_to_checked_ratio
FROM (
    SELECT
        CAST(SUM(CASE WHEN bag_type = 'Transfer' THEN 1 ELSE 0 END) AS FLOAT) / 
        SUM(CASE WHEN bag_type = 'Origin' THEN 1 ELSE 0 END) AS flight_ratio
    FROM
        bag_level
    GROUP BY
        company_id,
        flight_number,
        scheduled_departure_date_local
    HAVING
        SUM(CASE WHEN bag_type = 'Origin' THEN 1 ELSE 0 END) > 0
) AS flight_ratios;
