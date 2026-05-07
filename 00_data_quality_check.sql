/* ================================================
   OLIST MARKETING INTELLIGENCE
   File: 00_data_quality_check.sql
   Goal: Identify NULLs, duplicates and invalid 
   values across all 9 tables before analysis
   ================================================ */

-- Check each table for row count, NULLs in key columns,
-- duplicate IDs and invalid numeric values (price <= 0 etc.)
-- NULL placeholders keep all UNION ALL rows aligned

-- ORDERS: check for missing delivery dates and duplicate order IDs
SELECT
  'orders' AS table_name,
  COUNT(*) AS total_rows,
  COUNTIF(order_id IS NULL) AS null_col1,
  COUNTIF(customer_id IS NULL) AS null_col2,
  COUNTIF(order_status IS NULL) AS null_col3,
  COUNTIF(order_delivered_customer_date IS NULL) AS null_col4,
  COUNT(DISTINCT order_id) AS unique_ids,
  NULL AS invalid_values,
  NULL AS min_val,
  NULL AS max_val
FROM `ny-trees-466809.olist_ecommerce.orders`

UNION ALL

-- ORDER ITEMS: check for missing product/price info and price outliers
SELECT
  'order_items',
  COUNT(*),
  COUNTIF(order_id IS NULL),
  COUNTIF(product_id IS NULL),
  COUNTIF(price IS NULL),
  NULL,
  COUNT(DISTINCT order_id),
  COUNTIF(price <= 0),
  MIN(price),
  MAX(price)
FROM `ny-trees-466809.olist_ecommerce.items`

UNION ALL

-- CUSTOMERS: check for missing location data and duplicate customer IDs
SELECT
  'customers',
  COUNT(*),
  COUNTIF(customer_id IS NULL),
  COUNTIF(customer_unique_id IS NULL),
  COUNTIF(customer_zip_code_prefix IS NULL),
  COUNTIF(customer_state IS NULL),
  COUNT(DISTINCT customer_id),
  NULL, NULL, NULL
FROM `ny-trees-466809.olist_ecommerce.customers`

UNION ALL

-- PRODUCTS: check for missing category names and product weight
SELECT
  'products',
  COUNT(*),
  COUNTIF(product_id IS NULL),
  COUNTIF(product_category_name IS NULL),
  COUNTIF(product_weight_g IS NULL),
  NULL,
  COUNT(DISTINCT product_id),
  NULL, NULL, NULL
FROM `ny-trees-466809.olist_ecommerce.products`

UNION ALL

-- PAYMENTS: check for missing or zero payment values
SELECT
  'payments',
  COUNT(*),
  COUNTIF(order_id IS NULL),
  COUNTIF(payment_value IS NULL),
  COUNTIF(payment_value <= 0),
  NULL,
  COUNT(DISTINCT order_id),
  NULL,
  MIN(payment_value),
  MAX(payment_value)
FROM `ny-trees-466809.olist_ecommerce.payments`

UNION ALL

-- REVIEWS: check for missing scores and verify score range is 1-5
SELECT
  'reviews',
  COUNT(*),
  COUNTIF(order_id IS NULL),
  COUNTIF(review_score IS NULL),
  NULL, NULL,
  COUNT(DISTINCT order_id),
  NULL,
  MIN(review_score),
  MAX(review_score)
FROM `ny-trees-466809.olist_ecommerce.reviews`

UNION ALL

-- SELLERS: check for missing location data and duplicate seller IDs
SELECT
  'sellers',
  COUNT(*),
  COUNTIF(seller_id IS NULL),
  COUNTIF(seller_zip_code_prefix IS NULL),
  COUNTIF(seller_state IS NULL),
  NULL,
  COUNT(DISTINCT seller_id),
  NULL, NULL, NULL
FROM `ny-trees-466809.olist_ecommerce.sellers`

UNION ALL

-- GEOLOCATION: check for missing coordinates and invalid lat/lng ranges
-- Valid Brazil lat: -33 to 5 / lng: -74 to -28
SELECT
  'geolocation',
  COUNT(*),
  COUNTIF(geolocation_zip_code_prefix IS NULL),
  COUNTIF(geolocation_lat IS NULL),
  COUNTIF(geolocation_lng IS NULL),
  COUNTIF(geolocation_state IS NULL),
  COUNT(DISTINCT geolocation_zip_code_prefix),
  COUNTIF(geolocation_lat NOT BETWEEN -33 AND 5
       OR geolocation_lng NOT BETWEEN -74 AND -28),
  MIN(geolocation_lat),
  MAX(geolocation_lat)
FROM `ny-trees-466809.olist_ecommerce.geolocation`

UNION ALL

-- CATEGORY TRANSLATION: check for missing translations and duplicate categories
SELECT
  'category_translation',
  COUNT(*),
  COUNTIF(product_category_name IS NULL),
  COUNTIF(product_category_name_english IS NULL),
  NULL, NULL,
  COUNT(DISTINCT product_category_name),
  NULL, NULL, NULL
FROM `ny-trees-466809.olist_ecommerce.category_translation_clean`;