 -- 01_explore_and_filter.sql
-- Looking at the data, filtering and sorting

-- Q1: Let's look at the appointments table 
SELECT *
FROM appointments
LIMIT 10;

-- Q2: Small lookup tables 
SELECT * FROM services;
SELECT * FROM events;

-- Q3: only the columns I need
SELECT client_id, start, service, status
FROM appointments
LIMIT 10;

-- Q4: total number of bookings
SELECT COUNT(*) AS total_bookings
FROM appointments;

-- Q5: 10 most recent completed visits
SELECT client_id, start, service, price
FROM appointments
WHERE completed = 1
ORDER BY start DESC 
LIMIT 10;

-- Q6: number of completed visits
SELECT COUNT(*) AS completed_visits
FROM appointments
WHERE completed = 1;

-- Q7: completed visits in November 2026
SELECT client_id, start, service
FROM appointments
WHERE completed =1
		AND start >= '2026-11-01'
		AND start < '2026-12-01'
ORDER BY start;

-- Q8: all cancellations
SELECT client_id, start, status
FROM appointments
WHERE status LIKE 'cancelled%'
ORDER BY start;

-- Q9: dye services only
SELECT client_id, start, service
FROM appointments
WHERE service IN ('Haircut + Black Dye', 'Haircut + Colored Dye');