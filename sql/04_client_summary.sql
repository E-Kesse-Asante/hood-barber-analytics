-- Q1: one row per clients with visits, first/last visit, tenure, recency, spend and reliability
 WITH summary AS (
			SELECT client_id,
							  SUM(completed)																				AS visits,
							  MIN(CASE WHEN completed = 1 THEN start END)				AS first_visit,
							  MAX(CASE WHEN completed = 1 THEN start END)		    AS last_visit,
							  SUM(CASE WHEN completed = 1 THEN price END) 			AS est_spend,
							  SUM(status = 'cancelled_by_buyer')												AS client_cancels,
							  SUM(status = 'no_show')																	AS no_shows,
							  SUM(is_future)																					AS upcoming
			FROM appointments
			GROUP BY client_id
)
SELECT client_id,
				  visits,
				  date(first_visit)																										AS first_visit,
				  date(last_visit)																										AS last_visit,
				  ROUND(julianday(last_visit) - julianday(first_visit))								AS tenure_days,
				  ROUND(julianday('2026-12-14    22:54')  -  julianday(last_visit))		AS days_since_last,
				  est_spend,
				  client_cancels,
				  no_shows,
				  upcoming
FROM summary
WHERE visits > 0
ORDER BY visits DESC
LIMIT 15;



-- Q2: New clients per month. When did each client first come, does new client number correlate with campaigns
WITH firsts AS (
		   SELECT client_id,
							 MIN(start) AS first_visit
		   FROM appointments 
		   WHERE completed = 1
		   GROUP BY client_id 
)
SELECT strftime('%Y-%m', first_visit)      AS month,
				 COUNT(*)											AS new_clients,
				 CASE WHEN strftime('%Y-%m', first_visit)  IN
											(SELECT strftime('%Y-%m', start_date)   FROM events WHERE event_type = 'campaign')
							 THEN  'campaign'  ELSE  '  '  END AS campaign_month
FROM firsts
GROUP BY month
ORDER BY month;


--- Q3: campaign months vs other months, on average. Average new clients in campaign months vs other months (excluding sept 2025 because that is when this business started using the app for booking
WITH firsts AS (
			SELECT client_id, MIN(start)                       AS first_visit
			FROM appointments
			WHERE completed = 1
			GROUP BY client_id
),
monthly AS (
			SELECT strftime('%Y-%m', first_visit)       AS month,
							 COUNT(*)                                           AS new_clients
			FROM firsts 
			GROUP BY month
)
SELECT CASE WHEN month IN   (SELECT strftime('%Y-%m',  start_date)   FROM events WHERE event_type = 'campaign')
							  THEN 'Campaign month' ELSE 'Other month'   END AS month_type,
				 COUNT(*)												         AS months,
				 ROUND(AVG(new_clients),   1)               AS avg_new_clients
FROM monthly
-- WHERE month  <>  '2025-09'   NB: Commented this out because this business migrated to the square app in september, meaning there will definitely be an inflation. The real signal lies after october, where mostly clients would have started using the app already.
WHERE month NOT IN ('2025-08', '2025-09', '2025-10')
GROUP BY month_type;
