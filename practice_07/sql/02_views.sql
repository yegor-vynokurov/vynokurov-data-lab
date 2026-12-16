SET TIME ZONE 'UTC';


-- task 1
CREATE VIEW events_flat AS
SELECT event_id, user_id, event_type, event_time, product_id,
properties ->> 'source' AS source
FROM site_events;



SELECT source, 
count(*) AS events_cnt
FROM events_flat
GROUP BY source 
ORDER BY events_cnt DESC ;


EXPLAIN
SELECT source, 
count(*) AS events_cnt
FROM events_flat
GROUP BY source 
ORDER BY events_cnt DESC ;


-- site_events таблиця яку справді читає запит


-- taks 2
CREATE VIEW daily_events AS
SELECT
	event_time::date AS event_date,
	event_type,
	count(*) AS events_cnt
FROM
	site_events
GROUP BY
	event_date,
	event_type;

SELECT
	event_date,
	event_type,
	events_cnt
FROM
	daily_events
WHERE
	event_date >= timestamp '2025-11-28'
	AND event_date < timestamp '2025-12-01'
ORDER BY
	event_date,
	event_type;