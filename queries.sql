
USE blinkit_ops;

-- C1: Delivery compliance by city
SELECT
    c.city,
    COUNT(o.order_id) AS total_orders,
    SUM(o.within_10_min) AS successful_orders,
    ROUND(
        100.0 * SUM(o.within_10_min) / COUNT(o.order_id),
        2
    ) AS compliance_pct,
    ROUND(AVG(o.delivery_minutes), 2) AS avg_delivery_minutes
FROM orders o
JOIN dark_stores ds
    ON o.store_id = ds.store_id
JOIN clusters c
    ON ds.cluster_id = c.cluster_id
GROUP BY c.city
ORDER BY compliance_pct DESC;



-- C2: Delivery performance by day part
SELECT
    day_part,
    COUNT(*) AS total_orders,
    SUM(within_10_min) AS successful_orders,
    ROUND(
        100.0 * SUM(within_10_min) / COUNT(*),
        2
    ) AS compliance_pct,
    ROUND(AVG(delivery_minutes), 2) AS avg_delivery_minutes
FROM orders
GROUP BY day_part
ORDER BY compliance_pct DESC;



-- C3: Delivery performance by cluster
SELECT
    c.cluster_name,
    c.city,
    COUNT(o.order_id) AS total_orders,
    SUM(o.within_10_min) AS successful_orders,
    ROUND(
        100.0 * SUM(o.within_10_min) / COUNT(o.order_id),
        2
    ) AS compliance_pct,
    ROUND(AVG(o.delivery_minutes), 2) AS avg_delivery_minutes
FROM orders o
JOIN dark_stores ds
    ON o.store_id = ds.store_id
JOIN clusters c
    ON ds.cluster_id = c.cluster_id
GROUP BY c.cluster_id, c.cluster_name, c.city
ORDER BY compliance_pct ASC;



-- C4: Delivery performance by category
SELECT
    cat.category_name,
    COUNT(o.order_id) AS total_orders,
    SUM(o.within_10_min) AS successful_orders,
    ROUND(
        100.0 * SUM(o.within_10_min) / COUNT(o.order_id),
        2
    ) AS compliance_pct,
    ROUND(AVG(o.delivery_minutes), 2) AS avg_delivery_minutes
FROM orders o
JOIN categories cat
    ON o.category_id = cat.category_id
GROUP BY cat.category_id, cat.category_name
ORDER BY compliance_pct ASC;



-- C5: Three worst cluster/day-part combinations
WITH segment_performance AS (
    SELECT
        c.cluster_name,
        o.day_part,
        COUNT(*) AS total_orders,
        ROUND(
            100.0 * SUM(o.within_10_min) / COUNT(*),
            2
        ) AS compliance_pct,
        ROUND(AVG(o.delivery_minutes), 2) AS avg_delivery_minutes
    FROM orders o
    JOIN dark_stores ds
        ON o.store_id = ds.store_id
    JOIN clusters c
        ON ds.cluster_id = c.cluster_id
    GROUP BY c.cluster_id, c.cluster_name, o.day_part
    HAVING COUNT(*) >= 100
),
ranked_segments AS (
    SELECT
        *,
        RANK() OVER (ORDER BY compliance_pct ASC) AS performance_rank
    FROM segment_performance
)
SELECT
    performance_rank,
    cluster_name,
    day_part,
    total_orders,
    compliance_pct,
    avg_delivery_minutes
FROM ranked_segments
WHERE performance_rank <= 3
ORDER BY performance_rank;



-- C6: Worst-performing cluster in each city
WITH cluster_performance AS (
    SELECT
        c.city,
        c.cluster_name,
        COUNT(o.order_id) AS total_orders,
        ROUND(
            100.0 * SUM(o.within_10_min) / COUNT(o.order_id),
            2
        ) AS compliance_pct
    FROM orders o
    JOIN dark_stores ds
        ON o.store_id = ds.store_id
    JOIN clusters c
        ON ds.cluster_id = c.cluster_id
    GROUP BY c.city, c.cluster_id, c.cluster_name
),
ranked_clusters AS (
    SELECT
        *,
        RANK() OVER (
            PARTITION BY city
            ORDER BY compliance_pct ASC
        ) AS city_rank
    FROM cluster_performance
)
SELECT
    city,
    cluster_name,
    total_orders,
    compliance_pct
FROM ranked_clusters
WHERE city_rank = 1
ORDER BY city;



-- C7: Stores performing below network compliance
WITH network_performance AS (
    SELECT
        100.0 * SUM(within_10_min) / COUNT(*) AS network_compliance
    FROM orders
),
store_performance AS (
    SELECT
        ds.store_id,
        ds.store_name,
        COUNT(o.order_id) AS total_orders,
        ROUND(
            100.0 * SUM(o.within_10_min) / COUNT(o.order_id),
            2
        ) AS compliance_pct
    FROM dark_stores ds
    JOIN orders o
        ON ds.store_id = o.store_id
    GROUP BY ds.store_id, ds.store_name
)
SELECT
    sp.store_id,
    sp.store_name,
    sp.total_orders,
    sp.compliance_pct,
    ROUND(np.network_compliance, 2) AS network_compliance
FROM store_performance sp
CROSS JOIN network_performance np
WHERE sp.compliance_pct < np.network_compliance
ORDER BY sp.compliance_pct ASC;



-- C8: Weekly delivery performance trend
SELECT
    order_week,
    COUNT(*) AS total_orders,
    SUM(within_10_min) AS successful_orders,
    ROUND(
        100.0 * SUM(within_10_min) / COUNT(*),
        2
    ) AS compliance_pct,
    ROUND(AVG(delivery_minutes), 2) AS avg_delivery_minutes
FROM orders
GROUP BY order_week
ORDER BY order_week;


-- C9: Identify late-delivery problem areas by cluster and day part
SELECT
    c.cluster_name,
    o.day_part,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN o.delivery_minutes > 10 THEN 1 ELSE 0 END) AS late_orders,
    ROUND(
        100.0 * SUM(CASE WHEN o.delivery_minutes > 10 THEN 1 ELSE 0 END)
        / COUNT(*),
        2
    ) AS late_order_pct,
    ROUND(AVG(o.delivery_minutes), 2) AS avg_delivery_minutes
FROM orders o
JOIN dark_stores ds
    ON o.store_id = ds.store_id
JOIN clusters c
    ON ds.cluster_id = c.cluster_id
GROUP BY c.cluster_id, c.cluster_name, o.day_part
HAVING COUNT(*) >= 100
ORDER BY late_order_pct DESC;

-- C10: Examine existing indexes
SHOW INDEX FROM orders;

-- Check query execution plan before adding an index
EXPLAIN
SELECT *
FROM orders
WHERE store_id = 1
AND order_week = 7;

-- Create a composite index
CREATE INDEX idx_orders_store_week
ON orders(store_id, order_week);

-- Check query execution plan after adding the index
EXPLAIN
SELECT *
FROM orders
WHERE store_id = 1
AND order_week = 7;