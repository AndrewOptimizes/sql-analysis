-- Q1 uses a join to answer "Which agencies get the most requests?"
SELECT agencies.agency_name, count(*) AS total_requests
FROM agencies
JOIN requests ON agencies.agency = requests.agency
GROUP BY agencies.agency_name
ORDER BY total_requests DESC;


-- Q2 uses a CTE to answer "Which agencies have the most requests still open?"
WITH open_requests AS (
    SELECT agency, count(*) as still_open
    FROM requests
    WHERE closed_date IS NULL
    GROUP BY agency 
)

SELECT agencies.agency_name, open_requests.still_open
FROM open_requests
JOIN agencies ON open_requests.agency = agencies.agency
ORDER BY open_requests.still_open DESC;


-- Q3: Which boroughs file the most requests?
SELECT borough, count(*) as total_requests
FROM requests
WHERE borough <> 'Unspecified'
GROUP BY borough
ORDER BY total_requests DESC;


-- Q4: What are the 10 most common complaints?
SELECT complaint_type , count(*) as total_requests
FROM requests
GROUP BY complaint_type
ORDER BY total_requests DESC
LIMIT 10;


-- Q5: How many requests does an average agency get?
WITH agency_totals AS (
        SELECT agency , count(*) as total_requests
        FROM requests
        GROUP BY agency
        )
SELECT round(avg(total_requests)) as avg_per_agency
FROM agency_totals;


-- Q6: How does the number of requests change from one day to the next?
WITH daily AS (
    SELECT created_date::date AS day, count(*) AS total_requests
    FROM requests
    GROUP by day
)
SELECT 
    day, 
    total_requests,
    LAG(total_requests) OVER (ORDER BY day) AS previous_day,
    total_requests - LAG(total_requests) OVER (ORDER BY day) AS change
FROM daily
ORDER BY day;


-- Q7: How many agencies does it take to handle more than half of the requests?
WITH agency_totals AS (
    SELECT agency, count(*) AS total_requests
    FROM requests
    GROUP BY agency
),
running AS (
    SELECT agency, total_requests,
        sum(total_requests) OVER (ORDER BY total_requests DESC) AS running_total,
        sum(total_requests) OVER () AS all_requests
    FROM agency_totals
)
SELECT agency, total_requests, running_total,
        round(100 * running_total/all_requests, 1) AS running_pct
FROM running
ORDER BY running_total;


-- Q8: How fast does each agency close a request?
SELECT agency_name,
    count(closed_date) AS closed_requests,
    round(avg(extract(epoch from (closed_date-created_date))/3600), 1) as avg_hours
FROM requests
WHERE closed_date >= created_date
GROUP BY agency_name
ORDER BY avg_hours DESC;


-- Q9: What was the busiest day in each borough?
WITH borough_days AS (
    SELECT borough, created_date::date as day, count(*) as total_requests
    FROM requests
    WHERE borough <> 'Unspecified'
    GROUP BY borough, day
),
ranked AS (
    SELECT borough, day, total_requests,
        ROW_NUMBER() OVER (PARTITION BY borough ORDER BY total_requests DESC) as place
    FROM borough_days
)

SELECT borough, day, total_requests
FROM ranked 
WHERE place = 1
ORDER BY total_requests DESC;


-- Q10: What is each agency's top complaint, and how fast is it closed?
WITH complaint_list AS (
    SELECT agency_name, complaint_type, count(*) as total_requests,
        round(avg(extract(epoch from(closed_date-created_date))/3600), 1) AS avg_close_hours
    FROM requests
    GROUP BY agency_name, complaint_type
),
ranked AS (
    SELECT agency_name, complaint_type, total_requests, avg_close_hours,
        ROW_NUMBER() OVER (PARTITION BY agency_name ORDER BY total_requests DESC ) AS complaint_rank
    FROM complaint_list
)

SELECT agency_name, complaint_type, total_requests, avg_close_hours
FROM ranked
WHERE complaint_rank = 1
ORDER BY total_requests DESC;

 