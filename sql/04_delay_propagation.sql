-- Does a late flight delay the next one on the same aircraft?
-- LAG() finds the aircraft's previous departure from New York that day.
WITH legs AS (
    SELECT dep_delay,
           LAG(dep_delay) OVER (
               PARTITION BY tailnum, year, month, day
               ORDER BY sched_dep_time
           ) AS previous_delay
    FROM flights
    WHERE dep_delay IS NOT NULL AND tailnum IS NOT NULL
), grouped AS (
    SELECT dep_delay,
           CASE WHEN previous_delay <= 0  THEN '1. On time or early'
                WHEN previous_delay <= 15 THEN '2. 1 to 15 min late'
                WHEN previous_delay <= 60 THEN '3. 16 to 60 min late'
                ELSE '4. Over 60 min late' END AS previous_flight
    FROM legs
    WHERE previous_delay IS NOT NULL
)
SELECT previous_flight,
       COUNT(*) AS next_flights,
       ROUND(AVG(dep_delay), 1) AS avg_delay_min,
       ROUND(100.0 * COUNT(*) FILTER (WHERE dep_delay > 15) / COUNT(*), 1) AS late_pct
FROM grouped
GROUP BY previous_flight
ORDER BY previous_flight;
