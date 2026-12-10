SET TIME ZONE 'UTC';

-- task 1

EXPLAIN ANALYZE
SELECT
	event_id,
	event_type,
	event_time,
	product_id
FROM
	site_events
WHERE
	user_id = 1234
ORDER BY
	event_time;

/* 
 * Gather Merge  (cost=10756.29..10767.70 rows=98 width=30) (actual time=13.223..16.192 rows=91.00 loops=1)
  Workers Planned: 2
  Workers Launched: 2
  Buffers: shared hit=7225
  ->  Sort  (cost=9756.26..9756.37 rows=41 width=30) (actual time=9.434..9.437 rows=30.33 loops=3)
        Sort Key: event_time
        Sort Method: quicksort  Memory: 27kB
        Buffers: shared hit=7225
        Worker 0:  Sort Method: quicksort  Memory: 26kB
        Worker 1:  Sort Method: quicksort  Memory: 26kB
        ->  Parallel Seq Scan on site_events  (cost=0.00..9755.17 rows=41 width=30) (actual time=0.104..9.351 rows=30.33 loops=3)
              Filter: (user_id = 1234)
              Rows Removed by Filter: 166636
              Buffers: shared hit=7151
Planning Time: 0.095 ms
Execution Time: 16.223 ms
 */
	
-- так, читає: Parallel Seq Scan
	
	
CREATE INDEX site_events_user_id_idx ON site_events (user_id);


EXPLAIN ANALYZE
SELECT
	event_id,
	event_type,
	event_time,
	product_id
FROM
	site_events
WHERE
	user_id = 1234
ORDER BY
	event_time;

/*
 * Sort  (cost=370.76..371.01 rows=99 width=30) (actual time=0.169..0.173 rows=91.00 loops=1)
  Sort Key: event_time
  Sort Method: quicksort  Memory: 29kB
  Buffers: shared hit=89 read=3
  ->  Bitmap Heap Scan on site_events  (cost=5.19..367.48 rows=99 width=30) (actual time=0.050..0.155 rows=91.00 loops=1)
        Recheck Cond: (user_id = 1234)
        Heap Blocks: exact=89
        Buffers: shared hit=89 read=3
        ->  Bitmap Index Scan on site_events_user_id_idx  (cost=0.00..5.17 rows=99 width=0) (actual time=0.031..0.031 rows=91.00 loops=1)
              Index Cond: (user_id = 1234)
              Index Searches: 1
              Buffers: shared read=3
Planning:
  Buffers: shared hit=16 read=1
Planning Time: 0.189 ms
Execution Time: 0.190 ms
 */

-- ні, не читає база всю таблицю: є Bitmap Index Scan



-- task 2
EXPLAIN ANALYZE 
SELECT
	event_id,
	user_id,
	event_time
FROM
	site_events
WHERE
	event_type = 'payment_failed'
ORDER BY
	event_time DESC
LIMIT 30;


/*
 * Limit  (cost=10942.03..10945.52 rows=30 width=20) (actual time=9.197..11.154 rows=30.00 loops=1)
  Buffers: shared hit=7225
  ->  Gather Merge  (cost=10942.03..12710.22 rows=15182 width=20) (actual time=9.193..11.148 rows=30.00 loops=1)
        Workers Planned: 2
        Workers Launched: 2
        Buffers: shared hit=7225
        ->  Sort  (cost=9942.00..9957.82 rows=6326 width=20) (actual time=7.478..7.479 rows=22.00 loops=3)
              Sort Key: event_time DESC
              Sort Method: top-N heapsort  Memory: 29kB
              Buffers: shared hit=7225
              Worker 0:  Sort Method: top-N heapsort  Memory: 29kB
              Worker 1:  Sort Method: top-N heapsort  Memory: 29kB
              ->  Parallel Seq Scan on site_events  (cost=0.00..9755.17 rows=6326 width=20) (actual time=0.011..6.855 rows=5034.67 loops=3)
                    Filter: (event_type = 'payment_failed'::text)
                    Rows Removed by Filter: 161632
                    Buffers: shared hit=7151
Planning:
  Buffers: shared hit=16
Planning Time: 0.152 ms
Execution Time: 11.173 ms
 */

-- так в плані є вузол сорт

	
CREATE INDEX site_events_type_time_idx  ON site_events (event_type, event_time);
	
	
	
EXPLAIN ANALYZE 
SELECT
	event_id,
	user_id,
	event_time
FROM
	site_events
WHERE
	event_type = 'payment_failed'
ORDER BY
	event_time DESC
LIMIT 30;
	
	
	
/*
 * Limit  (cost=0.42..46.91 rows=30 width=20) (actual time=0.018..0.036 rows=30.00 loops=1)
  Buffers: shared hit=12 read=4
  ->  Index Scan Backward using site_events_type_time_idx on site_events  (cost=0.42..23477.90 rows=15150 width=20) (actual time=0.017..0.033 rows=30.00 loops=1)
        Index Cond: (event_type = 'payment_failed'::text)
        Index Searches: 1
        Buffers: shared hit=12 read=4
Planning:
  Buffers: shared hit=36 read=1
Planning Time: 0.175 ms
Execution Time: 0.046 ms
 */
	
-- ні, в плані немає вузлу сорт



-- task 3
CREATE INDEX site_events_event_time_idx   ON site_events (event_time);



EXPLAIN ANALYZE 
SELECT event_id, user_id, event_type, event_time
FROM site_events
WHERE date(event_time) = '2025-11-28';

/*
 * Gather  (cost=1000.00..11526.00 rows=2500 width=30) (actual time=15.665..18.744 rows=1372.00 loops=1)
  Workers Planned: 2
  Workers Launched: 2
  Buffers: shared hit=7151
  ->  Parallel Seq Scan on site_events  (cost=0.00..10276.00 rows=1042 width=30) (actual time=12.761..13.721 rows=457.33 loops=3)
        Filter: (date(event_time) = '2025-11-28'::date)
        Rows Removed by Filter: 166209
        Buffers: shared hit=7151
Planning:
  Buffers: shared hit=20 read=2
Planning Time: 0.192 ms
Execution Time: 18.823 ms
 */

-- Filter - рядок з умовою на дату


EXPLAIN ANALYZE 
SELECT event_id, user_id, event_type, event_time
FROM site_events
WHERE event_time >= timestamp '2025-11-28'
AND event_time < timestamp '2025-11-29';


/*
 * Index Scan using site_events_event_time_idx on site_events  (cost=0.42..67.06 rows=1382 width=30) (actual time=0.064..0.211 rows=1372.00 loops=1)
  Index Cond: ((event_time >= '2025-11-28 00:00:00'::timestamp without time zone) AND (event_time < '2025-11-29 00:00:00'::timestamp without time zone))
  Index Searches: 1
  Buffers: shared hit=23 read=7
Planning:
  Buffers: shared hit=3
Planning Time: 0.099 ms
Execution Time: 0.256 ms
 */

-- Index Cond - рядок з умовою на дату


-- task 4

CREATE INDEX site_events_event_time_brin  ON site_events USING brin  (event_time);


SELECT 
       pg_size_pretty(pg_relation_size('site_events_event_time_idx')) AS btree_size,
       pg_size_pretty(pg_relation_size('site_events_event_time_brin'))  AS brin_size;


-- BRIN менший


-- task 5

EXPLAIN ANALYZE
SELECT event_id, user_id, event_type, event_time
FROM site_events
WHERE properties @> '{"campaign": "black_friday"}';



/*
 * Gather  (cost=1000.00..10826.87 rows=717 width=30) (actual time=0.505..28.696 rows=798.00 loops=1)
  Workers Planned: 2
  Workers Launched: 2
  Buffers: shared hit=7151
  ->  Parallel Seq Scan on site_events  (cost=0.00..9755.17 rows=299 width=30) (actual time=14.483..23.074 rows=266.00 loops=3)
        Filter: (properties @> '{"campaign": "black_friday"}'::jsonb)
        Rows Removed by Filter: 166401
        Buffers: shared hit=7151
Planning Time: 0.080 ms
Execution Time: 28.755 ms
 */
-- так, Parallel Seq Scan в базі є, читає всю таблицю

CREATE INDEX site_events_properties_idx    ON site_events USING gin (properties);



EXPLAIN ANALYZE
SELECT event_id, user_id, event_type, event_time
FROM site_events
WHERE properties @> '{"campaign": "black_friday"}';


/*
 * Bitmap Heap Scan on site_events  (cost=190.28..2453.58 rows=783 width=30) (actual time=0.223..0.563 rows=798.00 loops=1)
  Recheck Cond: (properties @> '{"campaign": "black_friday"}'::jsonb)
  Heap Blocks: exact=137
  Buffers: shared hit=146
  ->  Bitmap Index Scan on site_events_properties_idx  (cost=0.00..190.09 rows=783 width=0) (actual time=0.199..0.200 rows=798.00 loops=1)
        Index Cond: (properties @> '{"campaign": "black_friday"}'::jsonb)
        Index Searches: 1
        Buffers: shared hit=9
Planning:
  Buffers: shared hit=95 read=4
Planning Time: 0.451 ms
Execution Time: 0.607 ms
 */

-- ні, seq scan в запиті немає