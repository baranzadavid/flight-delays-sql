-- Tables keep the original names, plus keys and types that protect the data.
DROP TABLE IF EXISTS flights, weather, planes, airports, airlines CASCADE;

CREATE TABLE airlines (
    carrier text PRIMARY KEY,
    name    text NOT NULL
);

CREATE TABLE airports (
    faa   text PRIMARY KEY,
    name  text NOT NULL,
    lat   numeric, lon numeric, alt integer,
    tz    numeric, dst text, tzone text
);

CREATE TABLE planes (
    tailnum text PRIMARY KEY,
    year    integer,          -- year built
    type    text, manufacturer text, model text,
    engines integer, seats integer, speed integer, engine text
);

CREATE TABLE weather (
    origin text REFERENCES airports (faa),
    year integer, month integer, day integer, hour integer,
    temp numeric, dewp numeric, humid numeric, wind_dir numeric, wind_speed numeric,
    wind_gust numeric, precip numeric, pressure numeric, visib numeric,
    time_hour timestamptz,
    PRIMARY KEY (origin, time_hour)
);

-- dest and tailnum have no foreign key: 4 destinations are missing from airports
-- and about 16% of flights use an aircraft that is not in planes.
CREATE TABLE flights (
    year integer, month integer, day integer,
    dep_time integer, sched_dep_time integer, dep_delay integer,
    arr_time integer, sched_arr_time integer, arr_delay integer,
    carrier text REFERENCES airlines (carrier),
    flight integer, tailnum text,
    origin text REFERENCES airports (faa), dest text,
    air_time integer, distance integer, hour integer, minute integer,
    time_hour timestamptz,
    PRIMARY KEY (time_hour, carrier, flight, origin)
);
CREATE INDEX flights_aircraft ON flights (tailnum, year, month, day, sched_dep_time);
