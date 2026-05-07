/* ================================================
   OLIST MARKETING INTELLIGENCE
   File: 03_geography.sql
   Goal: Analyze geographic distribution of customers
   and sellers, and identify supply/demand imbalances
   ================================================ */

-- 3.1 CUSTOMERS PER STATE
-- Number of unique customers and revenue per Brazilian state
CREATE OR REPLACE TABLE `ny-trees-466809.olist_ecommerce.result_customers_by_state` AS
SELECT
  c.customer_state AS state,
  COUNT(DISTINCT c.customer_unique_id) AS unique_customers,
  ROUND(SUM(i.price + i.freight_value), 2) AS total_revenue
FROM `ny-trees-466809.olist_ecommerce.orders` o
JOIN `ny-trees-466809.olist_ecommerce.customers` c ON o.customer_id = c.customer_id
JOIN `ny-trees-466809.olist_ecommerce.items` i ON o.order_id = i.order_id
WHERE o.order_status = 'delivered'
  AND o.order_purchase_timestamp >= '2017-01-01'
GROUP BY state
ORDER BY unique_customers DESC;


-- 3.2 SELLERS PER STATE
-- Number of unique sellers and revenue generated per state
-- Compare with customer distribution to find supply/demand gaps
CREATE OR REPLACE TABLE `ny-trees-466809.olist_ecommerce.result_sellers_by_state` AS
SELECT
  s.seller_state AS state,
  COUNT(DISTINCT s.seller_id) AS unique_sellers,
  ROUND(SUM(i.price + i.freight_value), 2) AS total_revenue
FROM `ny-trees-466809.olist_ecommerce.items` i
JOIN `ny-trees-466809.olist_ecommerce.sellers` s ON i.seller_id = s.seller_id
JOIN `ny-trees-466809.olist_ecommerce.orders` o ON i.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND o.order_purchase_timestamp >= '2017-01-01'
GROUP BY state
ORDER BY unique_sellers DESC;


-- 3.3 CUSTOMER VS SELLER STATE FLOW
-- Shows which states buy from which states
-- Helps identify cross-state logistics patterns and SP dominance
CREATE OR REPLACE TABLE `ny-trees-466809.olist_ecommerce.result_customer_seller_flow` AS
SELECT
  c.customer_state AS customer_state,
  s.seller_state AS seller_state,
  COUNT(DISTINCT o.order_id) AS total_orders
FROM `ny-trees-466809.olist_ecommerce.orders` o
JOIN `ny-trees-466809.olist_ecommerce.customers` c ON o.customer_id = c.customer_id
JOIN `ny-trees-466809.olist_ecommerce.items` i ON o.order_id = i.order_id
JOIN `ny-trees-466809.olist_ecommerce.sellers` s ON i.seller_id = s.seller_id
WHERE o.order_status = 'delivered'
  AND o.order_purchase_timestamp >= '2017-01-01'
GROUP BY customer_state, seller_state
ORDER BY total_orders DESC
LIMIT 30;