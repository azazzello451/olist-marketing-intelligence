/* ================================================
   OLIST MARKETING INTELLIGENCE
   File: 05_reviews.sql
   Goal: Analyze review score distribution, identify
   which categories and delivery times drive bad reviews
   ================================================ */

-- 5.1 REVIEW SCORE DISTRIBUTION
-- Overall distribution of review scores across all delivered orders
-- High percentage of 5-star reviews is a positive signal
CREATE OR REPLACE TABLE `ny-trees-466809.olist_ecommerce.result_review_distribution` AS
SELECT
  r.review_score,
  COUNT(*) AS total_reviews,
  ROUND(COUNT(*) / SUM(COUNT(*)) OVER() * 100, 2) AS percentage
FROM `ny-trees-466809.olist_ecommerce.reviews` r
JOIN `ny-trees-466809.olist_ecommerce.orders` o ON r.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND o.order_purchase_timestamp >= '2017-01-01'
GROUP BY r.review_score
ORDER BY r.review_score DESC;


-- 5.2 REVIEW SCORE BY CATEGORY
-- Average review score per product category
-- Identifies which categories consistently disappoint customers
-- Only includes categories with at least 100 reviews for statistical relevance
CREATE OR REPLACE TABLE `ny-trees-466809.olist_ecommerce.result_reviews_by_category` AS
SELECT
  COALESCE(c.product_category_name_english, 'unknown') AS category,
  COUNT(DISTINCT r.review_id) AS total_reviews,
  ROUND(AVG(r.review_score), 2) AS avg_review_score,
  COUNTIF(r.review_score <= 2) AS bad_reviews,
  ROUND(COUNTIF(r.review_score <= 2) / COUNT(*) * 100, 2) AS bad_review_pct
FROM `ny-trees-466809.olist_ecommerce.reviews` r
JOIN `ny-trees-466809.olist_ecommerce.orders` o ON r.order_id = o.order_id
JOIN `ny-trees-466809.olist_ecommerce.items` i ON o.order_id = i.order_id
JOIN `ny-trees-466809.olist_ecommerce.products` p ON i.product_id = p.product_id
LEFT JOIN `ny-trees-466809.olist_ecommerce.category_translation_clean` c
  ON p.product_category_name = c.product_category_name
WHERE o.order_status = 'delivered'
  AND o.order_purchase_timestamp >= '2017-01-01'
GROUP BY category
HAVING COUNT(DISTINCT r.review_id) >= 100
ORDER BY avg_review_score ASC;


-- 5.3 REVIEW SCORE BY DELIVERY STATUS: ON TIME VS LATE
-- Compare review scores for orders delivered before vs after estimated date
-- Quantifies how much late delivery hurts customer satisfaction
CREATE OR REPLACE TABLE `ny-trees-466809.olist_ecommerce.result_review_by_delivery_status` AS
SELECT
  CASE
    WHEN o.order_delivered_customer_date <= o.order_estimated_delivery_date
    THEN 'On time or early'
    ELSE 'Late'
  END AS delivery_status,
  COUNT(DISTINCT o.order_id) AS total_orders,
  ROUND(AVG(r.review_score), 2) AS avg_review_score,
  ROUND(AVG(
    DATE_DIFF(
      DATE(o.order_delivered_customer_date),
      DATE(o.order_purchase_timestamp),
      DAY)
  ), 1) AS avg_delivery_days
FROM `ny-trees-466809.olist_ecommerce.orders` o
JOIN `ny-trees-466809.olist_ecommerce.reviews` r ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_purchase_timestamp >= '2017-01-01'
GROUP BY delivery_status
ORDER BY avg_review_score DESC;


-- 5.4 WORST REVIEWED CATEGORIES WITH HIGH VOLUME
-- Focus on categories with many orders but bad reviews
-- These are the most impactful areas for improvement
-- High volume + bad reviews = biggest business risk
CREATE OR REPLACE TABLE `ny-trees-466809.olist_ecommerce.result_worst_categories` AS
SELECT
  COALESCE(c.product_category_name_english, 'unknown') AS category,
  COUNT(DISTINCT o.order_id) AS total_orders,
  ROUND(AVG(r.review_score), 2) AS avg_review_score,
  ROUND(SUM(i.price + i.freight_value), 2) AS total_revenue
FROM `ny-trees-466809.olist_ecommerce.reviews` r
JOIN `ny-trees-466809.olist_ecommerce.orders` o ON r.order_id = o.order_id
JOIN `ny-trees-466809.olist_ecommerce.items` i ON o.order_id = i.order_id
JOIN `ny-trees-466809.olist_ecommerce.products` p ON i.product_id = p.product_id
LEFT JOIN `ny-trees-466809.olist_ecommerce.category_translation_clean` c
  ON p.product_category_name = c.product_category_name
WHERE o.order_status = 'delivered'
  AND o.order_purchase_timestamp >= '2017-01-01'
GROUP BY category
HAVING COUNT(DISTINCT o.order_id) >= 500
ORDER BY avg_review_score ASC
LIMIT 15;