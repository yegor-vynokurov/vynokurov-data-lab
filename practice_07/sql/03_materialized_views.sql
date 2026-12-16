SET TIME ZONE 'UTC';


-- task 3
CREATE MATERIALIZED VIEW source_stats_mv AS
SELECT source,
count(*) AS events_cnt 
FROM events_flat
GROUP BY source;




EXPLAIN ANALYZE 
SELECT source, 
count(*) AS events_cnt
FROM events_flat
GROUP BY source 
ORDER BY events_cnt DESC ;

-- 91.932 ms

EXPLAIN ANALYZE 
SELECT source, 
events_cnt
FROM source_stats_mv
ORDER BY events_cnt DESC ;

-- 0.036 ms, запит до source_stats_mv виконався значно швидше


-- task 4
INSERT INTO site_events (event_id, user_id, event_type, event_time, product_id, properties)
VALUES (500001, 1234, 'page_view',   '2026-01-05 10:00', 15, '{"source": "tiktok", "campaign": "launch"}'),
       (500002, 1234, 'add_to_cart', '2026-01-05 10:02', 15, '{"source": "tiktok", "campaign": "launch"}'),
       (500003, 1234, 'checkout',    '2026-01-05 10:05', 15, '{"source": "tiktok", "campaign": "launch"}');




SELECT source, 
count(*) AS events_cnt
FROM events_flat
GROUP BY source 
ORDER BY events_cnt DESC ;

-- так, тікток є у відповіді




SELECT source, 
events_cnt
FROM source_stats_mv
ORDER BY events_cnt DESC ;


-- ні, немає тіктоку у відповіді


REFRESH MATERIALIZED VIEW source_stats_mv;


SELECT source, 
events_cnt
FROM source_stats_mv
ORDER BY events_cnt DESC ;

-- так, є тікток


-- task 5.1

REFRESH MATERIALIZED VIEW CONCURRENTLY source_stats_mv;

/*
 * Помилка SQL [55000]: ERROR: cannot refresh materialized view "public.source_stats_mv" concurrently
  Hint: Create a unique index with no WHERE clause on one or more columns of the materialized view.
 */

CREATE UNIQUE INDEX source_stats_mv_key ON source_stats_mv (source);


-- task 5.2
INSERT INTO site_events (event_id, user_id, event_type, event_time, product_id, properties)
VALUES (500004, 2001, 'page_view', '2026-01-06 18:30', 42, '{"source": "instagram", "campaign": "launch"}');


REFRESH MATERIALIZED VIEW CONCURRENTLY source_stats_mv;



SELECT source, 
events_cnt
FROM source_stats_mv
ORDER BY source ;
