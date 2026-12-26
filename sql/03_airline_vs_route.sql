-- Is an airline late, or does it fly difficult routes?
-- Each flight is compared with the average of its route and hour.
WITH flown AS (
    SELECT carrier, arr_delay,
           AVG(arr_delay) OVER (PARTITION BY origin, dest, hour) AS expected,
           COUNT(*)       OVER (PARTITION BY origin, dest, hour) AS peers
    FROM flights
    WHERE arr_delay IS NOT NULL
)
SELECT a.name AS airline,
       COUNT(*) AS flights,
       ROUND(AVG(f.arr_delay), 1) AS avg_arrival_delay,
       ROUND(AVG(f.arr_delay - f.expected), 1) AS vs_similar_flights,
       RANK() OVER (ORDER BY AVG(f.arr_delay)) AS rank_raw,
       RANK() OVER (ORDER BY AVG(f.arr_delay - f.expected)) AS rank_adjusted
FROM flown AS f
JOIN airlines AS a USING (carrier)
WHERE f.peers >= 30
GROUP BY a.name
HAVING COUNT(*) >= 1000
ORDER BY rank_adjusted;
