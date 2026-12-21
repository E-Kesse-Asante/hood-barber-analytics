-- Q1: attach each booking's service details from the service table 
SELECT a.client_id, a.start, a.service, s.price, s.duration_min
FROM appointments AS a
JOIN services AS s
	 ON a.service = s.service
WHERE a.completed = 1
LIMIT 10;

-- Q2: Bookings whose service isn't in the price table 
SELECT a.service, 
						COUNT(*) AS bookings
FROM appointments AS a
LEFT JOIN services AS s
	ON a.service = s.service
WHERE s.service IS NULL
GROUP BY a.service;

-- Q3: bookings that fell inside a closure period, by status 
SELECT e.event, a.status, 
									COUNT(*) AS bookings 
FROM events AS e
JOIN appointments AS a 
		ON date(a.start) BETWEEN e.start_date AND e.end_date
WHERE e.event_type = 'closure'
GROUP BY e.event, a.status
ORDER BY e.start_date;



--- TROUBLESHOOTING!
-- - The query above returned too many bookings for the fall break, meaning i missed something. And it was true, i was away october 3 to 15th, and not 23rd. Let's fix this-troubleshooting
-- SELECT * 
-- FROM events 
-- WHERE event = 'Fall Break 2026 away';

-- Let's correct the dates and export updated csv file 
-- UPDATE events
-- SET end_date = '2026-10-15'
-- WHERE event = 'Fall Break 2026 away';
-- 
-- 
-- Check if it worked, write changes, cemment out edit lines, export new events csv. And rerun previous query


-- - We need to check the christmas break and research fieldwork - troubleshoot! Changed the end dates. I called the clients on phone to cancel for one appointment in both the fall break and research field work 
-- SELECT *
-- FROM events 
-- WHERE event = 'Christmas Break 2025 away';
-- 
-- Update for Christmas 
-- UPDATE events 
-- SET end_date = '2026-01-08'
-- WHERE event = 'Christmas Break 2025 away';

--  Update for Research Field work away period 
-- UPDATE events
-- SET end_date = '2026-10-31'
-- WHERE event = 'Research Fieldwork 2026 away';

-- We can't keep tje two appointments as completed, it needs fixes; one (research fieldwork appointment was moved a day earlier - counts towards completed; and the other was cancelled over the phone) - TROUBLESHOOT!
-- let's find the two bookings that need manual correction
-- SELECT e.event, a.appointment_id, a.client_id, a.start
-- FROM appointments AS a
-- JOIN events AS e
-- 	ON date(a.start) BETWEEN e.start_date AND e.end_date
-- WHERE e.event_type = 'closure'
-- 	AND a.status = 'accepted';

-- Let's fix fall break: cancelled by phone but still marked as accepted in app
-- UPDATE appointments 
-- SET status = 'cancelled_by_seller',
-- 		 completed = 0
-- WHERE appointment_id = 'mnl2dtk6mppaab';

-- Let's fix for Research Fieldwork: called client to come a day early, so we have to shift the dat back one day; check and save both event and appointments csv 
-- UPDATE appointments 
-- SET start = datetime(start, '-1 day'),
-- 		 end   = datetime(end,   '-1 day')
-- WHERE appointment_id = 'ovf2eaxwibdsfu';



-- Q4 Bookings made in the 30 days after each campaign - assessing how well campaigns do 
SELECT e.event, e.start_date,
				  COUNT(a.appointment_id) AS bookings_made 
FROM events AS e
LEFT JOIN appointments AS a
		ON date(a.created_at) BETWEEN e.start_date AND date(e.start_date, '+30 days')
WHERE e.event_type = 'campaign'
GROUP BY e.event, e.start_date
ORDER BY e.start_date;

-- Another troibleshooting! First fall campaign was september 1st 2025 (the same time I started using the app). Fall campaign date needs to needs to changed 
-- UPDATE events
-- SET start_date = '2025-09-01',
-- 		 end_date   = '2025-09-01'
-- WHERE event = 'Fall 2025 campaign';

-- Check and save events.csv
-- SELECT *
-- FROM events;


-- Q5 My assumption/hypotheis in the business structure is that Friday - Sunday are my peak demand. Let's test this out. 
SELECT CASE 
					   WHEN strftime('%w', start) IN ('5', '6', '0') THEN 'Fri-Sun'
					   ELSE   'Mon-Thu'
			     END AS day_group,
				 COUNT(*) AS visits,
				 ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM appointments WHERE completed = 1), 1) AS pct_of_visits
FROM appointments
WHERE completed = 1
GROUP BY day_group;

-- Q6 Visits by time of day 
SELECT CASE 
						WHEN CAST(strftime('%H', start) AS INTEGER) < 12 THEN '1 Morning'
						WHEN CAST(strftime('%H', start) AS INTEGER) < 17 THEN '2 Afternoon'
						ELSE   '3 Evening'
				END AS time_of_day,
				COUNT(*) AS visits
FROM appointments
WHERE completed = 1
GROUP BY time_of_day
ORDER BY time_of_day;


 