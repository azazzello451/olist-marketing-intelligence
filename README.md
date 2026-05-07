# Olist Marketing Intelligence Dashboard

SQL + Power BI analysis of 100K real Brazilian e-commerce orders (2017–2018).

🔗 [View Live Dashboard](https://app.powerbi.com/view?r=eyJrIjoiYTdmY2I2NTctMzQ3Yi00MDFhLWI2ODktYzNkMGYwMTEzM2UwIiwidCI6IjU5NzUwMjY5LWRhYjUtNGE1ZC1iNzAxLWY3NDE1NjFiZTE3NSJ9)

---

## Workflow

Business questions were first analyzed in **Google BigQuery** using SQL — covering data quality, product performance, customer behavior, geography, delivery and reviews. The results were then visualized in **Power BI** as an interactive 4-page dashboard.

**Tech Stack:** BigQuery · SQL · Power BI · DAX

---

## Dashboard

### Sales
![Sales](images/01_sales.png)

### Customer
![Customer](images/02_customer.png)

### Customer Experience
![Customer Experience](images/03_customer_experience.png)

### Reviews
![Reviews](images/04_reviews.png)

---

## Key Findings

- **97%** of customers never return — retention is the biggest growth lever
- Delivery time is the strongest driver of satisfaction: 5★ orders arrive in 10.6 days, 1★ in 19.5 days
- Olist delivers in **12.98 days** vs a promised **25.35** — nearly twice as fast as expected
- São Paulo accounts for **70%** of all sellers and **39%** of all customers
- **77%** of customers rate their experience 4 or 5 stars

---

## Structure

```
sql/
├── 00_data_quality_check.sql
├── 01_products.sql
├── 02_customers.sql
├── 03_geography.sql
├── 04_customer_experience.sql
└── 05_reviews.sql
images/
├── 01_sales.png
├── 02_customer.png
├── 03_customer_experience.png
└── 04_reviews.png
```
