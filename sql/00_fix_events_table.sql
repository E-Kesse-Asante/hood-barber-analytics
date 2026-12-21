-- Added extra closure periods (times I was away for research work and family)
-- Let's first check the columns of the table
SELECT *
from events;

-- Insert dates of extra closure periods -- NOTE: INSERT adds rows every time it runs; highlight before running, then comment it out to avoid duplicates
INSERT INTO events (event, event_type, start_date, end_date)
VALUES ('Thanksgiving 2025 away', 'closure', '2025-11-26', '2025-12-03'),
				  ('Christmas Break 2025 away', 'closure', '2025-12-22', '2026-01-09'),
				  ('Valentines 2026 away', 'closure', '2026-02-12', '2026-02-19'),
				  ('Fall Break 2026 away', 'closure', '2026-10-03', '2026-10-23'),
				  ('Research Fieldwork 2026 away', 'closure', '2026-10-30', '2026-11-01'),
				  ('Thanksgiving 2026 away', 'closure', '2026-11-16', '2026-12-03');
				  
-- Let's check if it worked
SELECT *
FROM events;

--- How many copies of the same row do we have
SELECT event, start_date, COUNT(*) AS copies 
FROM events 
GROUP BY event, start_date
HAVING COUNT(*) > 1;

-- To fix this issue, we need to delete the extra copies 
-- DELETE FROM events
-- WHERE rowid NOT IN (
-- 				SELECT MIN(rowid)
-- 				FROM events
-- 				GROUP BY event, event_type, start_date, end_date
-- );
			

-- Let's check if it worked again if there are duplicates 
SELECT event, start_date, COUNT(*) AS copies 
FROM events 
GROUP BY event, start_date
HAVING COUNT(*) > 1;

-- Check table
SELECT *
FROM events;


-- Now, another problem is excel used a different order that sql doesn't recognize. We need to restructure the date format ; convert DD/MM/YYYY to YYYY-MM-DD
UPDATE events
SET start_date = substr(start_date, 7, 4) || '-' || substr(start_date, 4, 2) || '-' || substr(start_date, 1, 2),
		 end_date   = substr(end_date,   7, 4) || '-' || substr(end_date,   4, 2) || '-' || substr(end_date,   1, 2)
WHERE start_date LIKE '__/__/____';


-- Check 
SELECT * FROM events ORDER BY start_date;
