-- Q1: Business KPIs
SELECT COUNT(*)											AS completed_visits,
				  COUNT(DISTINCT client_id)     AS unique_clients,
				  SUM(price)										AS est_revenue,
				  ROUND(AVG(price), 2)				AS avg_price_per_visit
FROM appointments
WHERE completed = 1;

-- Q2: Cancellation rates 
SELECT COUNT(*) AS past_bookings,
				  ROUND(100.0 * SUM(status = 'cancelled_by_buyer') / COUNT(*), 1)  AS client_cancel_pct,
				  ROUND(100.0 * SUM(status = 'cancelled_by_seller') / COUNT(*), 1) AS my_cancel_pct,
				  ROUND(100.0 * SUM(status = 'no_show')					    / COUNT(*), 1) AS no_show_pct 
FROM appointments
WHERE is_future = 0;

-- Q3: How many bookings of each status
SELECT status,
				  COUNT (*) AS Bookings
FROM appointments 
GROUP BY status
ORDER BY bookings DESC;


-- Q4: Visits and Revenue per service 
SELECT service,
				  COUNT(*) AS visits,
				  SUM(price) AS est_revenue
FROM appointments
WHERE completed = 1
GROUP BY service
ORDER BY est_revenue DESC;

-- Q5 visits, revenue, and clients per month
SELECT strftime('%Y-%m', start)              AS month,
				  COUNT(*)								           AS visits,
				  SUM(price)							           AS est_revenue ,
				  COUNT(DISTINCT client_id)    AS clients
FROM appointments 
WHERE completed = 1
GROUP BY month
ORDER BY month;

-- Q6: TOP 10 clients by number of visits NB: This is a first, rough top 10, by visits only. In the real loyalty ranking we will add recency, tenure, consistency and reliability.
SELECT client_id,
				 COUNT(*)            AS visits,
				 SUM(price)         AS est_spend
FROM appointments 
WHERE completed = 1
GROUP BY client_id
ORDER BY visits DESC
LIMIT 10;

-- Q7: Online vs manual bookings: Who made the booking: client (Buyer) or me (Seller)
SELECT creator_type,
				 COUNT(*)    AS completed_visits 
FROM appointments
WHERE completed = 1
GROUP BY creator_type;

-- Q8: Clients with 5 or more completed visits 
SELECT client_id,
				  COUNT(*)     AS visits 
FROM appointments
WHERE completed = 1
GROUP BY client_id 
HAVING COUNT(*) >= 5
ORDER BY visits DESC;