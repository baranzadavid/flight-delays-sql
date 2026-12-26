-- When should you fly? Hours with fewer than 1,000 flights are left out.
SELECT hour,
       COUNT(*) AS departures,
       ROUND(AVG(dep_delay), 1) AS avg_delay_min,
       PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY dep_delay) AS median_delay_min,
       ROUND(100.0 * COUNT(*) FILTER (WHERE dep_delay > 15) / COUNT(*), 1) AS late_pct
FROM flights
WHERE dep_delay IS NOT NULL
GROUP BY hour
HAVING COUNT(*) >= 1000
ORDER BY hour;
