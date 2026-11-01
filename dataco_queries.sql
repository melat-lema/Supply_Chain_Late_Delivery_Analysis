-- Late Rate by shippment mode

select 
shipping_mode,
count(*) as order_line,
round(avg(late_delivery_risk) *100, 1) as late_pct
from orders_shipped
group by shipping_mode
order by late_pct desc;

-- promissed vs real days

SELECT
  shipping_mode,
  ROUND(AVG(days_scheduled), 2) AS avg_scheduled_days,
  ROUND(AVG(days_real), 2) AS avg_real_days,
  ROUND(AVG(days_real - days_scheduled), 2) AS avg_gap_days
FROM orders_shipped
GROUP BY shipping_mode
ORDER BY avg_gap_days DESC;

-- Late rate by market then region

SELECT
  market,
  COUNT(*) AS order_lines,
  ROUND(AVG(late_delivery_risk) * 100, 1) AS late_pct
FROM orders_shipped
GROUP BY market
ORDER BY late_pct DESC;

-- dtailed version 
SELECT
  market,
  order_region,
  COUNT(*) AS order_lines,
  ROUND(AVG(late_delivery_risk) * 100, 1) AS late_pct
FROM orders_shipped
GROUP BY market, order_region
ORDER BY late_pct DESC;

-- Late rate over time
SELECT
  order_month,
  COUNT(*) AS order_lines,
  ROUND(AVG(late_delivery_risk) * 100, 1) AS late_pct
FROM orders_shipped
GROUP BY order_month
ORDER BY order_month;

-- KPI query
SELECT
  COUNT(*) AS order_lines,
  COUNT(DISTINCT order_id) AS unique_orders,
  ROUND(AVG(late_delivery_risk) * 100, 1) AS late_pct,
  ROUND(AVG(days_real - days_scheduled), 2) AS avg_delay_days,
  ROUND(AVG(days_real), 2) AS avg_real_days,
  ROUND(AVG(days_scheduled), 2) AS avg_scheduled_days
FROM orders_shipped;

-- Categories with the worst late rates, with enough orders to trust

SELECT category_name,
       COUNT(*) AS order_lines,
       ROUND(AVG(late_delivery_risk) * 100, 1) AS late_pct
FROM orders_shipped
GROUP BY category_name
HAVING COUNT(*) >= 500
ORDER BY late_pct DESC
LIMIT 10;

-- Customer segment and payment type

SELECT customer_segment, COUNT(*) AS order_lines,
       ROUND(AVG(late_delivery_risk) * 100, 1) AS late_pct
FROM orders_shipped
GROUP BY customer_segment
ORDER BY late_pct DESC;

-- Does lateness cost money?
 SELECT late_delivery_risk,
       COUNT(*) AS order_lines,
       ROUND(AVG(benefit_per_order), 2) AS avg_profit,
       ROUND(SUM(sales), 0) AS total_sales
FROM orders_shipped
GROUP BY late_delivery_risk;

-- Rank regions within each market
SELECT market, order_region, late_pct,
       RANK() OVER (PARTITION BY market ORDER BY late_pct DESC) AS rank_in_market
FROM (
  SELECT market, order_region,
         ROUND(AVG(late_delivery_risk) * 100, 1) AS late_pct
  FROM orders_shipped
  GROUP BY market, order_region
) t
ORDER BY market, rank_in_market;


-- Month-over-month change
SELECT order_month, late_pct,
       ROUND(late_pct - LAG(late_pct) OVER (ORDER BY order_month), 1) AS change_vs_prev
FROM (
  SELECT order_month,
         ROUND(AVG(late_delivery_risk) * 100, 1) AS late_pct
  FROM orders_shipped
  GROUP BY order_month
) t
ORDER BY order_month;

-- Worst countries (with enough orders)

SELECT order_country, COUNT(*) AS order_lines,
       ROUND(AVG(late_delivery_risk) * 100, 1) AS late_pct
FROM orders_shipped
GROUP BY order_country
HAVING COUNT(*) >= 500
ORDER BY late_pct DESC
LIMIT 10;


