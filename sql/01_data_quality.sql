-- What is missing, and does it matter?
SELECT COUNT(*)                                             AS flights,
       COUNT(*) FILTER (WHERE dep_time IS NULL)             AS cancelled,
       COUNT(*) FILTER (WHERE dep_time IS NOT NULL AND arr_delay IS NULL) AS departed_without_arrival_delay,
       COUNT(*) FILTER (WHERE a.faa IS NULL)                AS unknown_destination,
       COUNT(*) FILTER (WHERE p.tailnum IS NULL)            AS unknown_aircraft
FROM flights AS f
LEFT JOIN airports AS a ON a.faa = f.dest
LEFT JOIN planes   AS p ON p.tailnum = f.tailnum;
