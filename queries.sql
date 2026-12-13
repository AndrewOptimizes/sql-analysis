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