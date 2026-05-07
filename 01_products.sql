/* ================================================
   OLIST MARKETING INTELLIGENCE
   File: 01_products.sql
   Goal: Analyze revenue trends, top/flop categories,
   seasonality and impact of product photos on sales
   ================================================ */

-- 1.1 MONTHLY REVENUE
-- Filter to 'delivered' orders only to exclude cancelled/invalid transactions
-- Exclude first 3 months (Sep/Oct/Dec 2016) as they are not representative
CREATE OR REPLACE TABLE `ny-trees-466809.olist_ecommerce.result_monthly_revenue` AS
SELECT
  FORMAT_DATE('%Y-%m', o.order_purchase_timestamp) AS month,
  COUNT(DISTINCT o.order_id) AS total_orders,
  ROUND(SUM(i.price + i.freight_value), 2) AS total_revenue
FROM `ny-trees-466809.olist_ecommerce.orders` o
JOIN `ny-trees-466809.olist_ecommerce.items` i ON o.order_id = i.order_id
WHERE o.order_status = 'delivered'
  AND o.order_purchase_timestamp >= '2017-01-01'
GROUP BY month
ORDER BY month;


-- 1.2 TOP & FLOP CATEGORIES
-- Join items → products → category translation to get English category names
-- Rank by total revenue to identify best and worst performing categories
CREATE OR REPLACE TABLE `ny-trees-466809.olist_ecommerce.result_top_categories` AS
SELECT
  COALESCE(c.product_category_name_english, 'unknown') AS category,
  COUNT(DISTINCT o.order_id) AS total_orders,
  ROUND(SUM(i.price + i.freight_value), 2) AS total_revenue,
  ROUND(AVG(i.price), 2) AS avg_price
FROM `ny-trees-466809.olist_ecommerce.orders` o
JOIN `ny-trees-466809.olist_ecommerce.items` i ON o.order_id = i.order_id
JOIN `ny-trees-466809.olist_ecommerce.products` p ON i.product_id = p.product_id
LEFT JOIN `ny-trees-466809.olist_ecommerce.category_translation_clean` c
  ON p.product_category_name = c.product_category_name
WHERE o.order_status = 'delivered'
  AND o.order_purchase_timestamp >= '2017-01-01'
GROUP BY category
ORDER BY total_revenue DESC;


-- 1.3 SEASONALITY
-- Brazilian seasons: Summer=Dec-Feb, Fall=Mar-May, Winter=Jun-Aug, Spring=Sep-Nov
-- Analyze revenue and order volume per season
CREATE OR REPLACE TABLE `ny-trees-466809.olist_ecommerce.result_seasonality` AS
SELECT
  CASE
    WHEN EXTRACT(MONTH FROM o.order_purchase_timestamp) IN (12, 1, 2) THEN 'Summer (Dec-Feb)'
    WHEN EXTRACT(MONTH FROM o.order_purchase_timestamp) IN (3, 4, 5)  THEN 'Fall (Mar-May)'
    WHEN EXTRACT(MONTH FROM o.order_purchase_timestamp) IN (6, 7, 8)  THEN 'Winter (Jun-Aug)'
    WHEN EXTRACT(MONTH FROM o.order_purchase_timestamp) IN (9, 10, 11) THEN 'Spring (Sep-Nov)'
  END AS season,
  COUNT(DISTINCT o.order_id) AS total_orders,
  ROUND(SUM(i.price + i.freight_value), 2) AS total_revenue,
  ROUND(AVG(i.price), 2) AS avg_price
FROM `ny-trees-466809.olist_ecommerce.orders` o
JOIN `ny-trees-466809.olist_ecommerce.items` i ON o.order_id = i.order_id
WHERE o.order_status = 'delivered'
  AND o.order_purchase_timestamp >= '2017-01-01'
GROUP BY season
ORDER BY total_revenue DESC;


-- 1.4 PRODUCT PHOTOS VS SALES
-- Check whether more product photos correlate with higher sales volume and revenue
CREATE OR REPLACE TABLE `ny-trees-466809.olist_ecommerce.result_photos_vs_sales` AS
SELECT
  p.product_photos_qty AS num_photos,
  COUNT(DISTINCT o.order_id) AS total_orders,
  ROUND(SUM(i.price + i.freight_value), 2) AS total_revenue,
  ROUND(AVG(i.price), 2) AS avg_price
FROM `ny-trees-466809.olist_ecommerce.orders` o
JOIN `ny-trees-466809.olist_ecommerce.items` i ON o.order_id = i.order_id
JOIN `ny-trees-466809.olist_ecommerce.products` p ON i.product_id = p.product_id
WHERE o.order_status = 'delivered'
  AND o.order_purchase_timestamp >= '2017-01-01'
  AND p.product_photos_qty IS NOT NULL
GROUP BY num_photos
ORDER BY num_photos;