SET TIME ZONE 'UTC';

-- task 2.1
WITH init AS (
SELECT
	order_id,
	created_at::date AS order_date,
	total_amount
FROM
	shop.orders
WHERE
	created_at >= timestamp '2025-12-01'
	AND created_at < timestamp '2025-12-04'
	AND status != 'cancelled'
	AND country_code = 'PL')
SELECT
	order_id,
	order_date,
	total_amount,
	sum(total_amount) OVER (PARTITION BY order_date) AS day_amount,
	round((total_amount / sum(total_amount) OVER (PARTITION BY order_date)) * 100, 2) AS share_pct
FROM
	init
ORDER BY order_date, share_pct DESC, order_id;

--task 2.2
WITH daily AS (
SELECT
	country_code,
	created_at::date AS order_date,
	sum(total_amount) AS amount
FROM
	shop.orders o
WHERE
	created_at >= timestamp '2025-12-01'
	AND created_at < timestamp '2026-01-01'
GROUP BY
	country_code,
	order_date
)
SELECT
	country_code,
	order_date,
	amount,
	sum(amount) OVER (PARTITION BY country_code
ORDER BY
	order_date) AS running_amount
FROM
	daily
ORDER BY country_code, order_date;


-- task 2.3
WITH daily AS (
SELECT
	created_at::date AS order_date,
	sum(total_amount) AS amount
FROM
	shop.orders o
WHERE
	created_at >= timestamp '2025-12-01'
	AND created_at < timestamp '2026-01-01'
	AND o.country_code = 'PL'
	AND status != 'cancelled'
GROUP BY
	order_date
)
SELECT
	order_date,
	amount,
	ROUND(AVG(amount) OVER (ORDER BY order_date
                                     ROWS BETWEEN 6 PRECEDING AND CURRENT ROW), 2) AS avg_7d
FROM
	daily
ORDER BY
	order_date;


-- task 2.4
SELECT
	pp.product_id,
	pp.valid_from,
	pp.price,
	FIRST_VALUE(pp.price) OVER (PARTITION BY pp.product_id
ORDER BY
	pp.valid_from) AS first_price,
	LAST_VALUE(pp.price) OVER (PARTITION BY pp.product_id
ORDER BY
	pp.valid_from
                                   ROWS BETWEEN UNBOUNDED PRECEDING
                                            AND UNBOUNDED FOLLOWING) AS last_price
FROM
	shop.product_prices pp
JOIN shop.products p ON
	p.product_id = pp.product_id
WHERE
	pp.country_code = 'PL'
	AND p.category_id = 9
	AND pp.valid_from >= DATE '2025-01-01'
AND pp.valid_from < DATE '2026-01-01'
	AND price IS NOT NULL
ORDER BY
	pp.product_id,
	pp.valid_from;

-- task 2.5
SELECT
	product_id,
	name,
	weight_kg,
	RANK() OVER (
	ORDER BY weight_kg) AS weight_rank,
	DENSE_RANK() OVER (
	ORDER BY weight_kg) AS weight_dense_rank
FROM
	shop.products
WHERE
	category_id = 8
ORDER BY
	weight_kg,
	product_id;

-- task 2.6
WITH grouped_orders AS (
SELECT
	country_code,
	DATE_TRUNC('month', created_at)::date AS month,
	sum(total_amount) AS amount
FROM
	shop.orders
WHERE
	created_at >= DATE '2025-01-01'
	AND created_at < DATE '2026-01-01'
	AND status != 'cancelled'
GROUP BY
	country_code,
	month
)
SELECT
	country_code,
	month,
	amount,
	LAG(amount) OVER (PARTITION BY country_code
ORDER BY
	month) AS prev_amount,
	round((amount - LAG(amount) OVER (PARTITION BY country_code ORDER BY month))/ LAG(amount) OVER (PARTITION BY country_code ORDER BY MONTH) * 100, 1) AS change_pct
FROM
	grouped_orders
ORDER BY
	country_code ,
	month


--task 2.7

WITH selected AS (
SELECT
	c.category_id,
	c.name AS category_name,
	oi.product_id,
	p.name AS product_name,
	sum(quantity) AS units_sold
FROM
	shop.order_items oi
JOIN shop.orders o ON
	oi.order_id = o.order_id
JOIN shop.products p ON
	p.product_id = oi.product_id
JOIN shop.categories c ON
	c.category_id = p.category_id
WHERE
	o.country_code = 'UA'
	AND o.created_at >= DATE '2025-12-01'
	AND o.created_at < DATE '2026-01-01'
	AND status != 'cancelled'
GROUP BY
	c.category_id,
	p.name,
	oi.product_id
),
choosed AS (
SELECT
	category_id,
	category_name,
	product_id,
	ROW_NUMBER() OVER (PARTITION BY category_id
ORDER BY
	units_sold DESC, product_id ) AS place,
	product_name,
	units_sold
FROM
	selected)
SELECT
	category_id,
	category_name,
	place,
	product_id,
	product_name,
	units_sold
FROM
	choosed
WHERE
	place <= 3
ORDER BY category_id, place;


--task 2.8
WITH selected AS (
SELECT
	o.customer_id ,
	o.order_id,
	payment_id,
	p.installment_no,
	amount,
	p.created_at,
	ROW_NUMBER() OVER (PARTITION BY o.customer_id ,
	o.order_id
ORDER BY
	p.created_at DESC, p.payment_id DESC ) AS row_numbers
FROM
	shop.orders o
JOIN shop.payments p ON
	o.order_id = p.order_id
WHERE
	o.country_code = 'PL'
	AND o.created_at >= DATE '2025-10-01'
	AND o.created_at < DATE '2025-11-01'
	AND p.status = 'succeeded'
	AND p.payment_type = 'payment'
	AND o.payment_method = 'installments'
)
SELECT
	customer_id ,
	order_id,
	payment_id,
	installment_no,
	amount,
	created_at
FROM
	selected
WHERE
	row_numbers = 1;