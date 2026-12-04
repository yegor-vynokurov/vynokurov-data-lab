SET TIME ZONE 'UTC';

-- task 1.1

WITH avg_amount AS (
SELECT
	avg(total_amount) AS avg_sum
FROM
	shop.orders
WHERE
	country_code = 'PL'
	AND created_at >= timestamp '2025-12-01'
	AND created_at < timestamp '2026-01-01')
SELECT
	order_id,
	created_at,
	total_amount,
	round(a.avg_sum, 2) AS avg_amount
FROM
	shop.orders o
CROSS JOIN avg_amount AS a
WHERE
	o.country_code = 'PL'
	AND o.created_at >= timestamp '2025-12-01'
	AND o.created_at < timestamp '2026-01-01'
	AND o.total_amount > 5 * a.avg_sum
ORDER BY
	o.total_amount DESC,
	o.order_id;


-- task 1.2
WITH 
customer_counts AS (
SELECT
	customer_id,
	country_code,
	count(*) AS cnt
FROM
	orders
WHERE
	created_at >= timestamp '2025-01-01'
	AND created_at < timestamp '2026-01-01'
GROUP BY
	customer_id,
	country_code)
SELECT
    country_code,
    COUNT(*) AS customers_cnt,
    COUNT(*) FILTER (WHERE cnt >= 2) AS repeat_customers_cnt,
    ROUND(AVG(cnt), 2) AS avg_orders
FROM customer_counts
GROUP BY country_code
ORDER BY country_code;

-- task 1.3
SELECT
	c.customer_id,
	first_name,
	last_name,
	phone
FROM
	shop.customers c
WHERE
	EXISTS (
	SELECT
		1
	FROM
		shop.orders o
	WHERE
		o.country_code = 'UA'
		AND o.status = 'returned_to_sender'
		AND o.created_at >= timestamp '2025-11-01'
		AND o.created_at < timestamp '2025-12-01'
		AND o.customer_id = c.customer_id)
ORDER BY
	c.customer_id;

-- task 1.4

WITH avg_cat AS (
SELECT
	category_id,
	avg(weight_kg) AS category_avg_weight
FROM
	shop.products
WHERE
	category_id IN (8, 9)
GROUP BY
	category_id)
SELECT
	product_id,
	sku,
	name,
	p.category_id,
	weight_kg,
	ROUND(ac.category_avg_weight, 3) AS category_avg_weight
FROM
	shop.products p
JOIN avg_cat ac ON
	p.category_id = ac.category_id
WHERE 
	weight_kg > category_avg_weight
ORDER BY
	p.category_id ,
	p.weight_kg DESC,
	p.product_id;

	

-- task 1.5

WITH december_orders AS (
SELECT
	order_id,
	pickup_point_id
FROM
	shop.orders o
WHERE
	o.delivery_type = 'pickup_point'
	AND o.created_at >= timestamp '2025-12-01'
	AND o.created_at < timestamp '2026-01-01')
SELECT
	point_id,
	point_type,
	number,
	address
FROM
	shop.pickup_points pp
LEFT JOIN shop.cities c ON
	pp.city_id = c.city_id
LEFT JOIN december_orders d ON
	d.pickup_point_id = pp.point_id
WHERE
	c.name = 'Ужгород'
	AND d.order_id IS NULL
ORDER BY
	point_id;

--task 1.6

WITH selected_data AS (
SELECT
	created_at::date AS order_date,
	count(order_id) AS orders_cnt,
	sum(total_amount) AS amount
	-- AS avg_daily_amount 
FROM
	shop.orders o
WHERE
	o.country_code = 'PL'
	AND o.created_at >= timestamp '2025-12-01'
	AND o.created_at < timestamp '2026-01-01'
	AND status != 'cancelled'
GROUP BY
	order_date
),
avg_value AS (
SELECT
	AVG(amount) AS avg_daily_amount
FROM
	selected_data 
)
SELECT
	order_date,
	orders_cnt,
	amount,
	round(avg_daily_amount, 2) AS avg_daily_amount
FROM
	selected_data
CROSS JOIN avg_value
WHERE
	amount > avg_daily_amount
ORDER BY
	order_date;

-- task 1.7
	
WITH RECURSIVE tree AS (
    SELECT parent_id, category_id, name --, 1 AS level, name AS path
    FROM shop.categories
    WHERE parent_id IS NULL
    UNION ALL
    SELECT c.parent_id, c.category_id, c.name --, t.level + 1, t.path || ' > ' || c.name
    FROM shop.categories AS c
    JOIN tree AS t ON c.parent_id = t.category_id
)
SELECT t.category_id AS section_id, 
t.name AS section_name, 
count(*) AS products_cnt
FROM tree t
JOIN shop.products p ON t.category_id = p.category_id
GROUP BY parent_id, t.category_id, t.name
ORDER BY products_cnt;
