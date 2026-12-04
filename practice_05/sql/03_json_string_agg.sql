SET TIME ZONE 'UTC';



-- task 3.1
SELECT
	product_id,
	name,
	COALESCE (attributes ->> 'chip',
	attributes ->> 'cpu') AS processor,
	(attributes ->> 'ram_gb')::int AS ram_gb,
	(attributes ->> 'storage_gb')::int AS storage_gb,
	(attributes ->> 'screen_in')::float AS screen_in
FROM
	shop.products
WHERE
	category_id = 8
ORDER BY
	ram_gb DESC,
	storage_gb DESC,
	product_id;

--task 3.2
SELECT
	product_id,
	name,
	COALESCE (attributes ->> 'chip',
	attributes ->> 'cpu') AS processor,
	(attributes ->> 'screen_in')::float AS screen_in,
	(attributes ->> 'storage_gb')::int AS storage_gb
FROM
	shop.products
WHERE
	category_id = 9
	AND (attributes ->> 'screen_in')::float >= 11
	AND (attributes ->> 'storage_gb')::int >= 256
ORDER BY
	screen_in DESC,
	storage_gb DESC,
	product_id;

-- task 3.3

SELECT
	product_id,
	name,
	attributes ->> 'color' AS color
FROM
	shop.products
WHERE
	(attributes ->> 'lte')::boolean = TRUE
	OR (attributes ->> 'cellular')::boolean = TRUE
ORDER BY product_id;

-- task 3.4
SELECT
	product_id,
	jsonb_build_object('sku', sku,
'name', p.name, 
'brand', b.name, 
'storage_gb', (attributes ->> 'storage_gb')::int,
'read_mbps', (attributes ->> 'read_mbps')::int
) AS card
FROM
	shop.products p
JOIN shop.brands b ON
	p.brand_id = b.brand_id
WHERE
	category_id = 22
ORDER BY
	product_id

--task 3.5
SELECT
	o.order_id,
	sum(oi.quantity) AS items_cnt,
	string_agg(p.name, '; ' ORDER BY sku) AS products
FROM
	shop.orders o
JOIN shop.order_items oi
ON
	o.order_id = oi.order_id
JOIN shop.products p ON
	oi.product_id = p.product_id
GROUP BY
	o.order_id
HAVING
	o.created_at >= '2025-12-24'
	AND o.created_at < '2025-12-25'
order by order_id;

-- task 3.6
SELECT
	b.brand_id,
	b.name AS brand_name,
	count(product_id) AS products_cnt,
	string_agg(DISTINCT c.name, ', ' ORDER BY c.name DESC) AS categories
FROM
	shop.brands b
JOIN shop.products p ON
	b.brand_id = p.brand_id
JOIN shop.categories c ON
	p.category_id = c.category_id
GROUP BY
	b.brand_id
ORDER BY
	b.brand_id;
