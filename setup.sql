DROP TABLE IF EXISTS requests;
CREATE TABLE requests(
    unique_key integer PRIMARY KEY,
    created_date timestamp,
    closed_date timestamp,
    agency text,
    agency_name text,
    complaint_type text,
    descriptor text,
    status text,
    borough text,
    incident_zip text
);
\copy requests from data/requests.csv (FORMAT csv, HEADER true )

DROP TABLE IF EXISTS agencies;
CREATE TABLE agencies(
    agency  text PRIMARY KEY,
    agency_name text
);

INSERT INTO agencies (agency, agency_name)
SELECT DISTINCT agency, agency_name
FROM requests;