-- =====================================================================
-- Customer Master Data Governance Project
-- Platform: Oracle Cloud Infrastructure (OCI) Autonomous AI Database
-- Author: Elman Gasimov
-- Date: August 2026
-- =====================================================================


-- =====================================================================
-- SECTION 1: TABLE CREATION
-- =====================================================================

-- Customers table (simulates master data from a CRM/ERP system)
CREATE TABLE customers (
  customer_id NUMBER,
  customer_name VARCHAR2(100),
  email VARCHAR2(100),
  country VARCHAR2(50),
  phone VARCHAR2(30)
);

-- Orders table (linked to customers via customer_id)
CREATE TABLE orders (
  order_id NUMBER,
  customer_id NUMBER,
  order_date DATE,
  amount NUMBER,
  status VARCHAR2(20)
);


-- =====================================================================
-- SECTION 2: SAMPLE DATA (intentionally includes data quality issues
-- for testing: duplicate emails, missing fields, orphan records)
-- =====================================================================

INSERT INTO customers VALUES (1, 'Acme Corp', 'contact@acme.com', 'Germany', '+49123456');
INSERT INTO customers VALUES (2, 'Beta Ltd', 'info@beta.com', 'Poland', NULL);
INSERT INTO customers VALUES (3, 'Gamma Inc', 'contact@acme.com', 'Germany', '+49123456');
INSERT INTO customers VALUES (4, 'Delta GmbH', NULL, 'Germany', '+49987654');
INSERT INTO customers VALUES (5, 'Epsilon SA', 'sales@epsilon.com', NULL, '+33111222');
INSERT INTO customers VALUES (6, 'Zeta Solutions', 'hello@zeta.com', 'France', '+33144556');
INSERT INTO customers VALUES (7, 'Omega Trade', 'info@omega.com', 'Türkiye', '+90212333');
INSERT INTO customers VALUES (8, 'Sigma Retail', 'contact@sigma.com', 'Türkiye', NULL);
INSERT INTO customers VALUES (9, 'Theta Logistics', NULL, 'Russia', '+74951234');
INSERT INTO customers VALUES (10, 'Kappa Industries', 'sales@kappa.com', 'Poland', '+48221122');
INSERT INTO customers VALUES (11, 'Lambda Foods', 'info@lambda.com', 'Germany', '+49332211');
INSERT INTO customers VALUES (12, 'Mu Pharma', 'contact@sigma.com', 'Türkiye', '+90212333');
INSERT INTO customers VALUES (13, 'Nu Tech', 'support@nu.com', NULL, '+48551234');
INSERT INTO customers VALUES (14, 'Xi Consulting', 'hello@xi.com', 'France', NULL);
INSERT INTO customers VALUES (15, 'Pi Manufacturing', 'info@pi.com', 'Russia', '+74957654');

COMMIT;

-- Orders data (order 109 intentionally references a non-existent
-- customer_id = 20, to simulate an "orphan record" data integrity issue)
INSERT INTO orders VALUES (101, 1, DATE '2026-01-15', 1200, 'Completed');
INSERT INTO orders VALUES (102, 1, DATE '2026-03-10', 800, 'Completed');
INSERT INTO orders VALUES (103, 2, DATE '2026-02-20', 500, 'Cancelled');
INSERT INTO orders VALUES (104, 3, DATE '2026-01-05', 2200, 'Completed');
INSERT INTO orders VALUES (105, 5, DATE '2025-11-11', 300, 'Completed');
INSERT INTO orders VALUES (106, 6, DATE '2026-04-01', 950, 'Completed');
INSERT INTO orders VALUES (107, 7, DATE '2026-02-14', 1800, 'Completed');
INSERT INTO orders VALUES (108, 10, DATE '2026-03-22', 400, 'Completed');
INSERT INTO orders VALUES (109, 20, DATE '2026-01-30', 700, 'Completed'); -- orphan record
INSERT INTO orders VALUES (110, 11, DATE '2026-04-15', 1100, 'Completed');

COMMIT;


-- =====================================================================
-- SECTION 3: DATA QUALITY CHECKS
-- =====================================================================

-- 3.1 Duplicate email addresses
SELECT email, COUNT(*) AS duplicate_count
FROM customers
GROUP BY email
HAVING COUNT(*) > 1;

-- 3.2 Missing phone numbers
SELECT customer_id, customer_name, country
FROM customers
WHERE phone IS NULL;

-- 3.3 Missing email addresses
SELECT customer_id, customer_name, country
FROM customers
WHERE email IS NULL;

-- 3.4 Missing country
SELECT customer_id, customer_name, email
FROM customers
WHERE country IS NULL;

-- 3.5 Customer count by country
SELECT country, COUNT(*) AS total_customers
FROM customers
GROUP BY country
ORDER BY total_customers DESC;

-- 3.6 Orphan records: orders referencing a non-existent customer
SELECT o.order_id, o.customer_id, o.amount
FROM orders o
LEFT JOIN customers c ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;


-- =====================================================================
-- SECTION 4: DATA QUALITY SUMMARY TABLE
-- (Consolidates individual checks into a single reportable table,
-- later used as the source for a Power BI / OCI Data Insights dashboard)
-- =====================================================================

CREATE TABLE data_quality_summary AS
SELECT 'Duplicate Emails' AS issue_type, COUNT(*) AS issue_count
FROM (
  SELECT email FROM customers
  WHERE email IS NOT NULL
  GROUP BY email HAVING COUNT(*) > 1
)
UNION ALL
SELECT 'Missing Phone', COUNT(*)
FROM customers WHERE phone IS NULL
UNION ALL
SELECT 'Missing Email', COUNT(*)
FROM customers WHERE email IS NULL
UNION ALL
SELECT 'Missing Country', COUNT(*)
FROM customers WHERE country IS NULL;

SELECT * FROM data_quality_summary;


-- =====================================================================
-- SECTION 5: DATA QUALITY SCORING
-- (Assigns each customer a 0-100 quality score based on completeness
-- and uniqueness criteria — a step beyond simple issue-spotting)
-- =====================================================================

CREATE TABLE customer_quality_score AS
SELECT
  customer_id,
  customer_name,
  (CASE WHEN email IS NOT NULL THEN 25 ELSE 0 END +
   CASE WHEN phone IS NOT NULL THEN 25 ELSE 0 END +
   CASE WHEN country IS NOT NULL THEN 25 ELSE 0 END +
   CASE WHEN email NOT IN (
     SELECT email FROM customers GROUP BY email HAVING COUNT(*) > 1
   ) THEN 25 ELSE 0 END) AS quality_score
FROM customers;

SELECT * FROM customer_quality_score
ORDER BY quality_score ASC;


-- =====================================================================
-- SECTION 6: BUSINESS INSIGHTS
-- (Connects data quality findings to business impact — revenue,
-- customer ranking, and regional performance)
-- =====================================================================

-- 6.1 Customer ranking by revenue
SELECT
  c.customer_name,
  c.country,
  SUM(o.amount) AS total_revenue,
  COUNT(o.order_id) AS total_orders,
  RANK() OVER (ORDER BY SUM(o.amount) DESC) AS revenue_rank
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
WHERE o.status = 'Completed'
GROUP BY c.customer_name, c.country
ORDER BY total_revenue DESC;

-- 6.2 Revenue at risk: revenue tied to customers with incomplete profiles
SELECT
  CASE WHEN c.email IS NULL OR c.phone IS NULL
       THEN 'Incomplete Profile' ELSE 'Complete Profile' END AS data_quality_status,
  SUM(o.amount) AS revenue,
  COUNT(DISTINCT c.customer_id) AS customer_count
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
WHERE o.status = 'Completed'
GROUP BY CASE WHEN c.email IS NULL OR c.phone IS NULL
              THEN 'Incomplete Profile' ELSE 'Complete Profile' END;

-- 6.3 Revenue and average order value by country
SELECT
  c.country,
  SUM(o.amount) AS revenue,
  COUNT(o.order_id) AS orders,
  ROUND(AVG(o.amount), 2) AS avg_order_value
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
WHERE o.status = 'Completed'
GROUP BY c.country
ORDER BY revenue DESC;

-- =====================================================================
-- END OF SCRIPT
-- =====================================================================
