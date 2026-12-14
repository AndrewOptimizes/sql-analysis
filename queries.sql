-- Q1 uses a join to answer "Which agencies get the most requests?"
SELECT agencies.agency_name, count(*) AS total_requests
FROM agencies
JOIN requests ON agencies.agency = requests.agency
GROUP BY agencies.agency_name
ORDER BY total_requests DESC;

-- Q2 uses a CTE to answer "Which agencies have the most requests still open?"
WITH open_requests AS(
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