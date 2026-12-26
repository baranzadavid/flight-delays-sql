# Why do flights leave late? A PostgreSQL analysis

SQL analysis of the 336,776 flights that left New York City in 2013. It uses joins, CTEs, window functions and conditional aggregation to answer business questions.

![Delays by hour and by previous flight](docs/delays.png)

## Findings

1. **Fly early.** 6% of departures leave over 15 minutes late at 5 a.m., against 37% at 9 p.m.
2. **Delays travel with the aircraft.** After a departure over an hour late, 83% of that aircraft's next departures from New York are also late. After one on time, 22%.
3. **Raw rankings can mislead.** ExpressJet has the second-worst average arrival delay, 16 minutes. Compared with flights on the same route and hour, it is only 0.7 minutes worse than average.
4. **Bad weather nearly triples the average delay.** It rises from 11 minutes in calm conditions to 30 with rain, snow or low visibility.

## Queries

| File | Question | SQL used |
|---|---|---|
| `01_data_quality` | What is missing? | `LEFT JOIN`, `FILTER` |
| `02_delay_by_hour` | When are delays worst? | `PERCENTILE_CONT`, `HAVING` |
| `03_airline_vs_route` | Late airline or hard route? | `AVG() OVER`, `RANK` |
| `04_delay_propagation` | Do delays pass to the next flight? | `LAG`, `CASE` |
| `05_weather` | What does bad weather cost? | Join on two columns, CTE |
| `06_worst_days` | Which was the worst day of each month? | `ROW_NUMBER`, running total |

The results are saved in `results/`, so you can read them without a database.

## Run it

You need PostgreSQL. With Docker, `docker compose up -d` starts one with the right settings. With your own server, create a database called `flights` and set `DATABASE_URL`.

```bash
python -m venv .venv
.venv\Scripts\activate        # Windows. On macOS or Linux: source .venv/bin/activate
pip install -r requirements.txt
python run.py
python -m pytest
```

To use another user or password in PowerShell:

```powershell
$env:DATABASE_URL = "postgresql://USER:PASSWORD@localhost:5432/flights"
```

## Data and limitations

Data: [nycflights13](https://github.com/machow/nycflights13), CC0 licence.

- The previous departure is the aircraft's last one *from New York*. Flights from other cities are not in the data.
- An aircraft delay and a bad day can happen together, so finding 2 is not proof of cause.
- 8,255 flights have no departure time and are treated as cancelled.
- "Similar flights" includes the airline's own flights, which makes the gap look smaller on routes with few airlines.

Developed with AI assistance.
