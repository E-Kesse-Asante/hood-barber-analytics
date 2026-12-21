-- Q1: Since client CO23 seems to be the most loyal; let's see each of customer CO23's visit, with previous visit and the days between 
SELECT client_id,
				  date(start) 																																									    AS visit_date,
				  date(LAG(start) OVER (PARTITION BY client_id ORDER BY start))         												AS previous_visit,
				  ROUND(julianday(start)
											- julianday(LAG(start) OVER (PARTITION BY client_id ORDER BY start)))				AS days_since_previous
FROM appointments
WHERE completed = 1
		AND client_id = 'C023'
ORDER BY start;

--- TROUBLESHOOTING: There were inconsistencies with the output from the query above. C023 always comes with 2 other clients for haircuts, and always books in his name. This changes everything for C023 in-terms of frequency of visit. We need to fix this 
-- Let's first check how many clients ever booked more than one person on the same day
SELECT COUNT(DISTINCT client_id) AS clients_with_group_bookings
FROM (
			SELECT client_id, date(start) AS day 
			FROM appointments 
			WHERE completed = 1
			GROUP BY client_id, day 
			HAVING COUNT(*) > 1
); 
-- The query above found 6 clients who booked for friends on the same day under their own name,
--          which inflates their visit counts. For a fair loyalty measure, count DISTINCT visit days; (one per client per day) and calculate the gaps between those days with LAG().

--- UPDATED after Troubleshooting 

-- Q1: C023's distinct visit days, the previous visit day, and the days in between 
WITH days AS (
			SELECT DISTINCT client_id, date(start) AS visit_day       ---- This new line add the DISTINCT to remove the repeated rows, so same day bookings become 1 visit day 
			FROM appointments
			WHERE completed = 1 
)
SELECT client_id,
				  visit_day,
				  LAG(visit_day) OVER (PARTITION BY client_id ORDER BY visit_day)                       				AS previous_visit,
				  julianday(visit_day)
				  - julianday(LAG(visit_day) OVER (PARTITION BY client_id ORDER BY visit_day)) 			AS days_since_previous
FROM days
WHERE client_id = 'C023'
ORDER BY visit_day;


-- Q2: each client's average gap and gap variability (clients with 4+ gaps)
-- Low variance (how spread out ther numbers are or visits are): very regular ;  High variance = irregular 
WITH days AS (
			 SELECT DISTINCT client_id, date(start) 																											AS visit_day 
			 FROM appointments 
			 WHERE completed = 1
), 
gaps AS (
		SELECT client_id, 
						  julianday(visit_day)
						  - julianday(LAG(visit_day) OVER (PARTITION BY client_id ORDER BY visit_day))			AS gap_days 
		FROM days
) 
SELECT client_id, 
				  COUNT(gap_days)																																					AS gaps,
				  ROUND(AVG(gap_days),    1)																																AS avg_gap_days,
				  ROUND(MIN(gap_days),   0)																																AS shortest_gap,
				  ROUND(MAX(gap_days),  0)																																AS longest_gap, 
				  ROUND(AVG(gap_days   *   gap_days)      -        AVG(gap_days)   *     AVG(gap_days),    1)			AS gap_variance
FROM gaps
WHERE gap_days     IS NOT NULL
GROUP BY client_id
HAVING COUNT(gap_days)    >= 4
ORDER BY avg_gap_days;


-- Q3: Rank clients by distinct visit days, comparing row_number, Rank and Dense_rank 
WITH v AS (
			SELECT client_id,
							  COUNT(DISTINCT date(start))                     AS visit_days,
							  COUNT(*)																 AS bookings,
							  SUM(price)                                                            AS est_spend
		    FROM appointments
			WHERE completed = 1
			GROUP BY client_id
)
SELECT client_id, visit_days, bookings, est_spend,
				  ROW_NUMBER()  OVER (ORDER BY visit_days  DESC)       AS row_num,
				  RANK()                     OVER (ORDER BY  visit_days DESC)       AS rank_num,
				  DENSE_RANK()    OVER (ORDER BY visit_days DESC)        AS dense_rank_num
FROM v 
ORDER BY visit_days DESC
LIMIT 15;


-- Q4 THE PARETO curve - cumulative share of revenue by client rank (revenue uses a;; bookings)
WITH spend AS (
			 SELECT client_id, SUM(price) AS est_spend
			 FROM appointments
			 WHERE completed = 1
			 GROUP BY client_id
),
ranked AS (
		   SELECT client_id, est_spend,
							 ROW_NUMBER()  OVER (ORDER BY est_spend DESC)       AS client_rank,
							 SUM(est_spend)  OVER (ORDER BY est_spend DESC
																			ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)     AS running_spend,
							SUM(est_spend)   OVER  ()                          AS total_spend,
							COUNT(*)    OVER  ()                                    AS n_clients
			FROM spend
)
SELECT  client_rank, client_id, est_spend,
				  ROUND(100.0   *   client_rank    /    n_clients,      1)      AS pct_of_clients,
				  ROUND(100.0   *   running_spend   /   total_spend,     1)     AS cum_pct_revenue
FROM ranked 
ORDER  BY  client_rank;


--  Q5a: Delete an older version of the view if one exists (does nothing if it doesn't)
-- DROP VIEW IF EXISTS client_summary; 
-- 
-- 


--  Q5b: create the client summary view - loyalty on distinct visit days, revenue on bookings; normally run once, write changes and comment it out 
-- CREATE VIEW client_summary AS 
-- WITH days AS (
-- 			SELECT DISTINCT client_id,  date(start) 																					AS visit_day
-- 			FROM appointments 
-- 			WHERE completed = 1
-- ),
-- gaps AS (
-- 		  SELECT  client_id,
-- 							julianday(visit_day)
-- 							- julianday(LAG(visit_day)    OVER    (PARTITION BY client_id ORDER BY visit_day))      AS gap_days
-- 		  FROM days
-- ),
-- gap_stats AS (
-- 		 SELECT client_id,
-- 						   ROUND(AVG(gap_days),    1)   AS avg_gap_days,
-- 						   ROUND(AVG(gap_days   *    gap_days)   -   AVG(gap_days)   *    AVG(gap_days),   1)       AS gap_variance
-- 		FROM gaps
-- 		WHERE gap_days IS NOT NULL
-- 		GROUP BY client_id
-- ), 
-- summary  AS  (
-- 			SELECT  client_id,
-- 							   COUNT(DISTINCT CASE WHEN completed = 1 THEN date(start)    END)           AS visit_days,
-- 							   SUM(completed)																														 AS bookings,
-- 							   MIN(CASE WHEN completed = 1 THEN  start  END)													AS first_visit,
-- 							   MAX(CASE WHEN completed = 1 THEN  start  END)													 AS last_visit,
-- 							   SUM(CASE WHEN completed = 1 THEN  price  END)													 AS est_spend,
-- 							   SUM(status = 'cancelled_by_buyer')																					 AS client_cancels,
-- 							   SUM(status = 'no_show')																					                         AS no_shows,
-- 							   SUM(is_future)																					                                         AS upcoming,
-- 							   COUNT(*)																																	AS total_bookings
-- 			 FROM appointments
-- 			 GROUP BY client_id
-- )
-- SELECT   s.client_id,
-- 					s.visit_days,
-- 					s.bookings,
-- 					ROUND(1.0   *   s.bookings  / s.visit_days, 2)																				AS avg_party_size, 
-- 					s.first_visit,
-- 					s.last_visit,
-- 					ROUND(julianday(s.last_visit)  -  julianday(s.first_visit))                                                     AS tenure_days,
-- 					ROUND(julianday('2026-12-14 22:54')   -    julianday(s.last_visit))                                   AS days_since_last,
-- 					s.est_spend,
-- 					s.client_cancels,
-- 					s.no_shows,
-- 					s.upcoming,
-- 					s.total_bookings,
-- 					g.avg_gap_days,
-- 					g.gap_variance
-- FROM summary AS s
-- LEFT JOIN gap_stats AS g
-- 		ON s.client_id = g.client_id
-- WHERE s.visit_days    >  0;

-- One-time setup: commented out after running so the view isn't dropped or re-created by accident; uncomment only to rebuild it


-- Q6a: Check the view
SELECT COUNT(*) AS clients
FROM client_summary;

--Q6b:   Top 15 clients by distinct visit days 
SELECT *
FROM client_summary
ORDER BY visit_days DESC
Limit 15;

