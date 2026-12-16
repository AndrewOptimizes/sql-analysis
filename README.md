# NYC 311 service request SQL analysis (11/1/26 - 11/10/26)
An analysis of 107,793 NYC 311 service requests from all 5 boroughs, created Nov 1–10, 2026. NYPD receives almost half of all requests and closes them in about 3 hours, while HPD (housing) has the largest backlog, with more than 4× the open requests of any other agency. Requests peak on Mondays, and how long a resident waits (from 3 hours to 17 days) depends mostly on which agency gets the request.

## Dataset
Dataset was pulled from "https://data.cityofnewyork.us/d/erm2-nwe9" on Dec 12, 2026 and contains every request in NYC created Nov 1–10, 2026. The dataset is not in the repo and requires Setup's curl command to download it. The table contains 107,793 records.

## Setup
Requires the following:
- Postgres.app
- psql on PATH

and then run the following commands:
```bash
git clone https://github.com/AndrewOptimizes/sql-analysis.git

cd sql-analysis

mkdir data

curl -o data/requests.csv 'https://data.cityofnewyork.us/resource/erm2-nwe9.csv?$select=unique_key,created_date,closed_date,agency,agency_name,complaint_type,descriptor,status,borough,incident_zip&$where=created_date>=%272026-11-01%27+AND+created_date<%272026-11-11%27&$order=created_date&$limit=200000'

createdb nyc311

psql -d nyc311 -f setup.sql

psql -d nyc311 -f queries.sql
```


## Findings
| Q | Question | Answer | So what |
|---|---|---|---|
| Q1 | Which agencies get the most requests? | NYPD (police) 48,309; HPD (housing) 26,131; DSNY (sanitation) 8,315; of 107,793 | NYPD alone gets 45% of all 311 requests, nearly 1 in 2. How NYPD handles 311 shapes most residents' experience of it.     |
| Q2 | Which agencies have the most requests still open? | HPD 5,765 open; DPR (parks) 1,298; DOHMH (health) 1,075; NYPD 4 | HPD has more than 4× the open requests of any other agency. If the city wants to cut its backlog, housing is where to start.       |
| Q3 | Which boroughs file the most requests? | Brooklyn 34,139; Queens 25,495; Manhattan 23,458; Bronx 20,942; Staten Island 3,651 | Brooklyn and Queens file 55% of all requests. Staten Island files about 1/9 as many as Brooklyn. These are raw counts, so bigger boroughs file more, and a high count doesn't by itself mean worse service.  |
| Q4 | What are the 10 most common complaints? | Illegal Parking 19,650; Noise - Residential 10,418; HEAT/HOT WATER 9,329; Blocked Driveway 5,740  | The high number of parking complaints and noise is not surprising in a very dense population area like NYC. November starts to get cold, so inefficient heating is also an urgent fix needed.  |
| Q5 | How many requests does an average agency get? | 7,700 (14 agencies) | The average is misleading. NYPD's 48,309 pulls it up, and 11 of the 14 agencies get fewer than 7,700. Don't use it to plan any single agency's staffing.   |
| Q6 | How does the number of requests change from one day to the next? | Nov 2 has 11,809; Nov 9 has 12,829 (+2,778, the biggest jump); Nov 7 has 9,217 (the lowest) | The two busiest days, Nov 2 and Nov 9, are both Mondays, and the quietest, Nov 7, is a Saturday. Requests pile up at the start of the week, so that's when 311 needs the most staff.   |
| Q7 | How many agencies does it take to handle more than half of the requests? | NYPD 44.8%; + HPD 69.1%; 5 agencies 87.9% | Two agencies cover more than half of all requests, and five cover 88%. Changes to how those five handle 311 would reach almost 9 in 10 residents who use it. |
| Q8 | How fast does each agency close a request? | NYPD 3.0 h; DHS (homeless services) 13.9 h; HPD 164.3 h; DCWP (consumer protection) 418.8 h, the slowest | Closing times range from 3 hours (NYPD) to about 17 days (DCWP). HPD averages about 7 days. How long a resident waits depends mostly on which agency gets their request. |
| Q9 | What was the busiest day in each borough? | Bronx, Brooklyn, Manhattan: Nov 9; Queens: Nov 8 (2,984); Staten Island: Nov 4 (438) | Bronx, Brooklyn and Manhattan peaked on Monday, Nov 9. Queens peaked on a Sunday (Nov 8), and Staten Island on a Wednesday (Nov 4). Queens and Staten Island don't follow the citywide Monday peak, so they may need their own staffing pattern. |
| Q10 | What is each agency's top complaint, and how fast is it closed? | NYPD Illegal Parking 19,650, 2.8 h; HPD HEAT/HOT WATER 9,329, 32.6 h; DOHMH Rodent 839, 271.9 h; EDC Noise - Helicopter 94, none closed | Top complaints close at very different speeds. Illegal parking closes in about 3 hours, but rodent complaints take about 11 days. Rodents are the slowest high-volume complaint and the clearest place to speed things up.  |

## Data Caveats
| Caveat | The numbers | What it means |
|---|---|---|
| Requests closed before they were created | 76 (DEP 47, DOT 26, NYPD 3); Q8 leaves them out | These would give negative closing times, so it wouldn't make sense to include them. They're 76 of 107,793 requests (0.07%), too few to change any agency's average much. |
| One agency has no closed requests | EDC: 0 of 94 closed; no row in Q8, no hours in Q10 | There's no closing time for EDC, so it can't be compared on speed. Q8 shows 13 agencies, not 14. EDC's 94 open requests in Q2 are all of its requests. |
| Some averages rest on few requests | Q8: OTI 9 closed requests, OOS (sheriff) 32 | With so few requests, one unusually slow request moves the average by many hours. Treat OTI's and OOS's times as rough, and don't rank them against the larger agencies. |
| No borough given | 108 requests say Unspecified; Q3 and Q9 leave them out | 108 is 0.1% of all requests. Even if they all belonged to one borough, the Q3 ranking wouldn't change, since the closest two boroughs are about 2,000 apart. |

## Tools Used
| Tool | Where (queries.sql) |
|---|---|
| PostgreSQL 19 (Postgres.app) and psql | All queries |
| Joins (`JOIN`) | Q1, Q2 |
| CTEs (`WITH`) | Q2, Q5, Q6, Q7, Q9, Q10 |
| Window function: `LAG` | Q6: change from the day before |
| Window functions: running `sum() OVER (ORDER BY …)` and `sum() OVER ()` | Q7: running % of all requests |
| Window function: `ROW_NUMBER() OVER (PARTITION BY …)` | Q9, Q10: the top 1 in each group |
