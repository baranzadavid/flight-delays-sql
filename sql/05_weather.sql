-- How much does bad weather add? Matches each flight to its airport's hourly weather.
WITH conditions AS (
    SELECT f.dep_delay, f.dep_time,
           CASE WHEN w.visib < 2   THEN 'Low visibility'
                WHEN w.precip > 0  THEN 'Rain or snow'
                WHEN w.wind_speed >= 20 THEN 'Strong wind only'
                ELSE 'Calm' END AS weather
    FROM flights AS f
    JOIN weather AS w ON w.origin = f.origin AND w.time_hour = f.time_hour
)
SELECT weather, COUNT(*) AS flights,
       ROUND(AVG(dep_delay), 1) AS avg_delay_min,
       ROUND(100.0 * COUNT(*) FILTER (WHERE dep_time IS NULL) / COUNT(*), 1) AS cancelled_pct
FROM conditions
GROUP BY weather
ORDER BY avg_delay_min DESC;
