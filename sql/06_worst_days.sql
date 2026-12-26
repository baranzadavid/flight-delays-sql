-- The worst day of each month, with a running total of cancellations.
WITH daily AS (
    SELECT make_date(year, month, day) AS date, month,
           COUNT(*) AS flights,
           COUNT(*) FILTER (WHERE dep_time IS NULL) AS cancelled,
           ROUND(AVG(dep_delay), 1) AS avg_delay_min
    FROM flights
    GROUP BY year, month, day
), ranked AS (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY month ORDER BY avg_delay_min DESC) AS position,
           SUM(cancelled) OVER (ORDER BY date) AS cancelled_so_far
    FROM daily
)
SELECT date, flights, cancelled, avg_delay_min, cancelled_so_far
FROM ranked
WHERE position = 1
ORDER BY date;
