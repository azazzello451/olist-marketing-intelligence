/* ================================================
   OLIST MARKETING INTELLIGENCE
   File: 02_customers.sql
   Goal: Analyze customer demographics and geographic
   distribution across Brazilian states and cities
   ================================================ */

-- 2.1 CUSTOMER DEMOGRAPHICS BY STATE
-- Orders, unique customers and revenue per Brazilian state
CREATE OR REPLACE TABLE `ny-trees-466809.olist_ecommerce.result_customers_by_state` AS
SELECT
  c.customer_state AS state,
  COUNT(DISTINCT o.order_id) AS total_orders,
  COUNT(DISTINCT c.customer_unique_id) AS unique_customers,
  ROUND(SUM(i.price + i.freight_value), 2) AS total_revenue
FROM `ny-trees-466809.olist_ecommerce.orders` o
JOIN `ny-trees-466809.olist_ecommerce.customers` c ON o.customer_id = c.customer_id
JOIN `ny-trees-466809.olist_ecommerce.items` i ON o.order_id = i.order_id
WHERE o.order_status = 'delivered'
  AND o.order_purchase_timestamp >= '2017-01-01'
GROUP BY state
ORDER BY total_orders DESC;


-- 2.2 TOP 20 CITIES BY UNIQUE CUSTOMERS
-- Identify which cities generate the most customers for Olist
CREATE OR REPLACE TABLE `ny-trees-466809.olist_ecommerce.result_top_cities` AS
SELECT
  c.customer_city AS city,
  c.customer_state AS state,
  COUNT(DISTINCT c.customer_unique_id) AS unique_customers
FROM `ny-trees-466809.olist_ecommerce.customers` c
GROUP BY city, state
ORDER BY unique_customers DESC
LIMIT 20;


-- 2.3 PURCHASE FREQUENCY DISTRIBUTION
-- Shows how many customers bought 1x, 2x, 3x etc.
-- Key insight: reveals customer retention problem if most buy only once
CREATE OR REPLACE TABLE `ny-trees-466809.olist_ecommerce.result_purchase_frequency` AS
SELECT
  frequency,
  COUNT(*) AS total_customers,
  ROUND(COUNT(*) / SUM(COUNT(*)) OVER() * 100, 2) AS percentage
FROM (
  SELECT
    c.customer_unique_id,
    COUNT(DISTINCT o.order_id) AS frequency
  FROM `ny-trees-466809.olist_ecommerce.orders` o
  JOIN `ny-trees-466809.olist_ecommerce.customers` c ON o.customer_id = c.customer_id
  WHERE o.order_status = 'delivered'
  GROUP BY c.customer_unique_id
)
GROUP BY frequency
ORDER BY frequency;


-- 2.4 RECENCY BUCKETS
-- Group customers by how recently they last purchased
-- Helps identify active vs sleeping vs lost customers
CREATE OR REPLACE TABLE `ny-trees-466809.olist_ecommerce.result_recency_buckets` AS
SELECT
  CASE
    WHEN days_since_last_purchase <= 90  THEN '0-3 months'
    WHEN days_since_last_purchase <= 180 THEN '3-6 months'
    WHEN days_since_last_purchase <= 365 THEN '6-12 months'
    ELSE 'over 1 year'
  END AS recency_bucket,
  COUNT(*) AS total_customers,
  ROUND(AVG(monetary), 2) AS avg_spent
FROM (
  SELECT
    c.customer_unique_id,
    DATE_DIFF(DATE '2018-09-04', DATE(MAX(o.order_purchase_timestamp)), DAY) AS days_since_last_purchase,
    ROUND(SUM(i.price + i.freight_value), 2) AS monetary
  FROM `ny-trees-466809.olist_ecommerce.orders` o
  JOIN `ny-trees-466809.olist_ecommerce.customers` c ON o.customer_id = c.customer_id
  JOIN `ny-trees-466809.olist_ecommerce.items` i ON o.order_id = i.order_id
  WHERE o.order_status = 'delivered'
  GROUP BY c.customer_unique_id
)
GROUP BY recency_bucket
ORDER BY recency_bucket;