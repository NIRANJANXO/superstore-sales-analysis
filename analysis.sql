-- Superstore Business Performance Analysis (SQL)
-- Table: orders (import superstore_clean.csv into SQLite, e.g. with DB Browser for SQLite)
-- Dataset: Superstore Sales, 8,399 order lines, Jan 2009 - Dec 2012

-- Q0. Overall picture
SELECT MIN(Order_Date) AS first_order, MAX(Order_Date) AS last_order,
       COUNT(*) AS order_lines, COUNT(DISTINCT Order_ID) AS orders,
       ROUND(SUM(Sales)) AS sales, ROUND(SUM(Profit)) AS profit,
       ROUND(SUM(Profit)*100.0/SUM(Sales),1) AS margin_pct
FROM orders;

-- Q1. Which regions earn the weakest margin?  (aggregation with GROUP BY)
SELECT Region, ROUND(SUM(Sales)) AS sales, ROUND(SUM(Profit)) AS profit,
       ROUND(SUM(Profit)*100.0/SUM(Sales),1) AS margin_pct
FROM orders GROUP BY Region ORDER BY profit;

-- Q2. Which product categories / sub-categories lose money?
SELECT Product_Category AS category, ROUND(SUM(Sales)) AS sales, ROUND(SUM(Profit)) AS profit
FROM orders GROUP BY Product_Category ORDER BY profit DESC;

SELECT Product_Category AS category, Product_Sub_Category AS sub_category,
       ROUND(SUM(Sales)) AS sales, ROUND(SUM(Profit)) AS profit
FROM orders GROUP BY 1,2 ORDER BY profit LIMIT 6;

-- Q3. Does discounting hurt profit?
SELECT CASE WHEN Discount = 0 THEN '0%'
            WHEN Discount <= 0.05 THEN '1-5%'
            WHEN Discount <= 0.10 THEN '6-10%'
            ELSE '>10%' END AS discount_band,
       COUNT(*) AS lines, ROUND(AVG(Profit),1) AS avg_profit_per_line
FROM orders GROUP BY discount_band ORDER BY MIN(Discount);

-- Q4. Year-over-year sales growth  (window function: LAG)
WITH y AS (
  SELECT SUBSTR(Order_Date,1,4) AS yr, SUM(Sales) AS s, SUM(Profit) AS p
  FROM orders GROUP BY yr)
SELECT yr, ROUND(s) AS sales, ROUND(p) AS profit,
       ROUND((s - LAG(s) OVER (ORDER BY yr))*100.0 / LAG(s) OVER (ORDER BY yr),1) AS sales_growth_pct
FROM y;

-- Q5. Top customer in each region  (window function: RANK)
SELECT * FROM (
  SELECT Region, Customer_Name, ROUND(SUM(Sales)) AS sales,
         RANK() OVER (PARTITION BY Region ORDER BY SUM(Sales) DESC) AS rk
  FROM orders GROUP BY Region, Customer_Name)
WHERE rk = 1 ORDER BY sales DESC;

-- Q6. How much of the business is loss-making?
SELECT ROUND(SUM(CASE WHEN Profit < 0 THEN 1 ELSE 0 END)*100.0/COUNT(*),1) AS pct_loss_lines,
       ROUND(SUM(CASE WHEN Profit < 0 THEN Profit ELSE 0 END)) AS total_loss
FROM orders;

-- Q7. Do small orders lose money?  (order-size bands with CASE)
SELECT CASE WHEN Sales < 500 THEN '1: under 500'
            WHEN Sales < 2000 THEN '2: 500-2000'
            WHEN Sales < 10000 THEN '3: 2000-10000'
            ELSE '4: 10000+' END AS size_band,
       COUNT(*) AS lines, ROUND(SUM(Profit)) AS profit,
       ROUND(SUM(CASE WHEN Profit < 0 THEN 1 ELSE 0 END)*100.0/COUNT(*),1) AS pct_loss_lines
FROM orders GROUP BY size_band ORDER BY size_band;

-- Q8. JOIN: biggest losing orders in regions below the company-wide average margin (10.2%)
CREATE TABLE region_summary AS
SELECT Region, ROUND(SUM(Profit)*100.0/SUM(Sales),1) AS region_margin
FROM orders GROUP BY Region;

SELECT o.Order_ID, o.Region, o.Product_Sub_Category, o.Sales, o.Profit, r.region_margin
FROM orders o
JOIN region_summary r ON o.Region = r.Region
WHERE o.Profit < 0 AND r.region_margin < 10.2
ORDER BY o.Profit LIMIT 20;
