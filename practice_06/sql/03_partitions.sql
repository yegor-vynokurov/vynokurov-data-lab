SET TIME ZONE 'UTC';

-- task 6.1
CREATE TABLE events_by_quarter (
    event_id   bigint         NOT NULL,
    user_id    integer   NOT NULL,
    event_type text      NOT NULL,
    event_time timestamp NOT NULL,
    product_id integer   NOT NULL,
    properties jsonb     NOT NULL,
    PRIMARY KEY (event_id, event_time)
) PARTITION BY RANGE (event_time);

CREATE TABLE events_2025_q1 PARTITION OF events_by_quarter
    FOR VALUES FROM ('2025-01-01') TO ('2025-04-01');

CREATE TABLE events_2025_q2 PARTITION OF events_by_quarter
    FOR VALUES FROM ('2025-04-01') TO ('2025-07-01');

CREATE TABLE events_2025_q3 PARTITION OF events_by_quarter
    FOR VALUES FROM ('2025-07-01') TO ('2025-10-01');

CREATE TABLE events_2025_q4 PARTITION OF events_by_quarter
    FOR VALUES FROM ('2025-10-01') TO ('2026-01-01');



INSERT
	INTO
	events_by_quarter (event_id,
	user_id,
	event_type,
	event_time,
	product_id,
	properties)
SELECT
	event_id,
	user_id,
	event_type,
	event_time,
	product_id,
	properties
FROM
	site_events;

SELECT
	tableoid::regclass AS partition_name ,
	count(*) AS events_cnt
FROM
	events_by_quarter
	--WHERE created_at < '2024-03-01'
GROUP BY
	partition_name
ORDER BY
	partition_name;


-- task 6.2
