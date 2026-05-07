/* ================================================
   OLIST MARKETING INTELLIGENCE
   File: 04_customer_experience.sql
   Goal: Analyze order values, delivery times,
   cancellation rates and payment preferences
   ================================================ */

-- 4.1 AVERAGE ORDER VALUE & DELIVERY TIME
-- Calculate average spend per order and average delivery time in days
-- Compare actual vs estimated delivery time
CREATE OR REPLACE TABLE `ny-trees-466809.olist_ecommerce.result_avg_order_delivery` AS
SELECT
  ROUND(AVG(i.price + i.freight_value), 2) AS avg_order_value,
  ROUND(AVG(
    DATE_DIFF(
      DATE(o.order_delivered_customer_date),
      DATE(o.order_purchase_timestamp),
      DAY)
  ), 1) AS avg_delivery_days,
  ROUND(AVG(
    DATE_DIFF(
      DATE(o.order_estimated_delivery_date),
      DATE(o.order_purchase_timestamp),
      DAY)
  ), 1) AS avg_estimated_days
FROM `ny-trees-466809.olist_ecommerce.orders` o
JOIN `ny-trees-466809.olist_ecommerce.items` i ON o.order_id = i.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_purchase_timestamp >= '2017-01-01';


-- 4.2 CANCELLATION RATE PER MONTH
-- Calculate percentage of cancelled vs total orders per month
-- Low cancellation rate is a positive signal for platform health
CREATE OR REPLACE TABLE `ny-trees-466809.olist_ecommerce.result_cancellation_rate` AS
SELECT
  FORMAT_DATE('%Y-%m', order_purchase_timestamp) AS month,
  COUNT(*) AS total_orders,
  COUNTIF(order_status = 'canceled') AS cancelled_orders,
  ROUND(COUNTIF(order_status = 'canceled') / COUNT(*) * 100, 2) AS cancellation_rate_pct
FROM `ny-trees-466809.olist_ecommerce.orders`
WHERE order_purchase_timestamp >= '2017-01-01'
GROUP BY month
ORDER BY month;


-- 4.3 DELIVERY TIME VS REVIEW SCORE
-- Check whether longer delivery times lead to lower review scores
-- Key insight: delivery time is the strongest driver of customer satisfaction
CREATE OR REPLACE TABLE `ny-trees-466809.olist_ecommerce.result_delivery_vs_review` AS
SELECT
  r.review_score,
  COUNT(DISTINCT o.order_id) AS total_orders,
  ROUND(AVG(
    DATE_DIFF(
      DATE(o.order_delivered_customer_date),
      DATE(o.order_purchase_timestamp),
      DAY)
  ), 1) AS avg_delivery_days,
  ROUND(AVG(i.price + i.freight_value), 2) AS avg_order_value
FROM `ny-trees-466809.olist_ecommerce.orders` o
JOIN `ny-trees-466809.olist_ecommerce.items` i ON o.order_id = i.order_id
JOIN `ny-trees-466809.olist_ecommerce.reviews` r ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_purchase_timestamp >= '2017-01-01'
GROUP BY r.review_score
ORDER BY r.review_score DESC;


-- 4.4 PAYMENT METHODS OVERVIEW
-- Breakdown of payment types by order count, revenue and installments
-- Installments are culturally important in Brazil
CREATE OR REPLACE TABLE `ny-trees-466809.olist_ecommerce.result_payment_methods` AS
SELECT
  p.payment_type,
  COUNT(DISTINCT p.order_id) AS total_orders,
  ROUND(SUM(p.payment_value), 2) AS total_revenue,
  ROUND(AVG(p.payment_value), 2) AS avg_payment_value,
  ROUND(AVG(p.payment_installments), 1) AS avg_installments
FROM `ny-trees-466809.olist_ecommerce.payments` p
JOIN `ny-trees-466809.olist_ecommerce.orders` o ON p.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND o.order_purchase_timestamp >= '2017-01-01'
GROUP BY payment_type
ORDER BY total_orders DESC;


-- 4.5 PAYMENT METHOD BY STATE
-- Which payment methods are preferred in each Brazilian state
-- Useful for regional marketing and payment strategy
CREATE OR REPLACE TABLE `ny-trees-466809.olist_ecommerce.result_payment_by_state` AS
SELECT
  c.customer_state AS state,
  p.payment_type,
  COUNT(DISTINCT p.order_id) AS total_orders
FROM `ny-trees-466809.olist_ecommerce.payments` p
JOIN `ny-trees-466809.olist_ecommerce.orders` o ON p.order_id = o.order_id
JOIN `ny-trees-466809.olist_ecommerce.customers` c ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
  AND o.order_purchase_timestamp >= '2017-01-01'
GROUP BY state, payment_type
ORDER BY state, total_orders DESC;


-- 4.6 ON TIME VS LATE DELIVERY
-- Compare review scores for orders delivered on time vs late
-- Quantifies the business impact of late deliveries
CREATE OR REPLACE TABLE `ny-trees-466809.olist_ecommerce.result_delivery_status` AS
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
GROUP BY delivery_status;