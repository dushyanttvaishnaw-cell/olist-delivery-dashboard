-- Extracts for the dashboard. Runs against the database built in
-- olist-ecommerce-sql (same v_orders / v_items views).
-- Each SELECT is saved to its own CSV by build_extracts.sh.
SET search_path TO olist;

-- @monthly_state: one row per month x customer state
SELECT
    order_month,
    customer_state,
    CASE
        WHEN customer_state IN ('SP','RJ','MG','ES')                          THEN 'Southeast'
        WHEN customer_state IN ('PR','SC','RS')                               THEN 'South'
        WHEN customer_state IN ('DF','GO','MT','MS')                          THEN 'Center-West'
        WHEN customer_state IN ('BA','SE','AL','PE','PB','RN','CE','PI','MA') THEN 'Northeast'
        ELSE 'North'
    END                                                         AS region,
    count(*)                                                    AS orders,
    round(sum(gmv), 2)                                          AS gmv,
    count(*) FILTER (WHERE delivered_customer_at IS NOT NULL)   AS delivered,
    count(*) FILTER (WHERE is_late)                             AS late,
    round(sum(days_to_deliver), 1)                              AS sum_delivery_days,
    count(review_score)                                         AS reviews,
    sum(review_score)                                           AS sum_review,
    count(*) FILTER (WHERE review_score = 1)                    AS one_star
FROM v_orders
WHERE order_month BETWEEN '2017-01-01' AND '2018-08-01'
GROUP BY 1, 2, 3
ORDER BY 1, 2;

-- @lateness_reviews: delivery vs promised date bucket, by month x state
SELECT
    order_month,
    customer_state,
    CASE
        WHEN delivered_customer_at::date - estimated_delivery_date::date <= -7 THEN '7+ days early'
        WHEN delivered_customer_at::date - estimated_delivery_date::date <= 0  THEN '0-6 days early'
        WHEN delivered_customer_at::date - estimated_delivery_date::date <= 3  THEN '1-3 days late'
        WHEN delivered_customer_at::date - estimated_delivery_date::date <= 7  THEN '4-7 days late'
        ELSE '8+ days late'
    END                       AS bucket,
    count(*)                  AS orders,
    sum(review_score)         AS sum_review,
    count(review_score)       AS reviews
FROM v_orders
WHERE delivered_customer_at IS NOT NULL
  AND order_month BETWEEN '2017-01-01' AND '2018-08-01'
GROUP BY 1, 2, 3
ORDER BY 1, 2, 3;

-- @category_state: revenue by category, month x state
SELECT
    order_month,
    customer_state,
    category,
    count(DISTINCT order_id)  AS orders,
    round(sum(price), 2)      AS revenue
FROM v_items
WHERE order_month BETWEEN '2017-01-01' AND '2018-08-01'
GROUP BY 1, 2, 3
ORDER BY 1, 2, 3;

-- @orders_detail: order level, for Tableau (lets you build anything)
SELECT
    order_id,
    customer,
    customer_state,
    order_month,
    purchased_at::date            AS purchase_date,
    items,
    product_revenue,
    freight,
    gmv,
    days_to_deliver,
    is_late,
    delivered_customer_at::date - estimated_delivery_date::date AS days_vs_estimate,
    review_score
FROM v_orders
WHERE order_month BETWEEN '2017-01-01' AND '2018-08-01';
