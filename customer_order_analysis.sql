-- Show all customers
SELECT * 
FROM customers;

-- Show all orders
SELECT * 
FROM orders;

-- Count total customers
SELECT count(*) AS total_customers
FROM customers;

-- Count total orders
SELECT count(order_id) AS total_orders
FROM orders;

-- Show customers from Budapest
SELECT *
FROM customers
WHERE city='Budapest';

-- Show Gold membership customers
SELECT *
FROM customers
WHERE membership_type='Gold';

-- Show Electronics orders only
SELECT *
FROM orders
WHERE category='Electronics';

-- Orders with price greater than 500
SELECT *
FROM orders
WHERE price>500;

-- Sort orders by price descending
SELECT *
FROM orders
ORDER BY price DESC;

-- Find youngest and oldest customers
SELECT MIN(age) AS youngest,
MAX(age) AS oldest
FROM customers;

-- Show customer name and products ordered
SELECT customer_name,
product_name
FROM customers c
JOIN orders o
on c.customer_id=o.customer_id;

-- Show customer city and product ordered
SELECT city,
product_name
FROM customers c
JOIN orders o
on c.customer_id=o.customer_id;

-- Show membership type and product purchased
SELECT membership_type,
product_name
FROM customers c
JOIN orders o
on c.customer_id=o.customer_id;

-- Show complete customer + order information
SELECT *
FROM customers c
LEFT JOIN orders o
ON c.customer_id=o.customer_id;

-- Customers from Budapest and their orders
SELECT * 
FROM customers c
JOIN orders o
ON c.customer_id=o.customer_id
WHERE c.city='Budapest';

-- Customers who never ordered
SELECT * 
FROM customers c
LEFT JOIN orders o
ON c.customer_id=o.customer_id
WHERE o.order_id is NUll;

-- Total revenue
SELECT SUM((price*quantity)-discount) AS total_revenue
FROM orders;

-- Average order value
SELECT ROUND(AVG((price*quantity)-discount),2) AS AVG_order_value
FROM orders;

-- Total quantity sold
SELECT SUM(quantity) as total_quantity
FROM orders;

-- Average customer age
SELECT ROUND(AVG(age),2) AS AVG_customer_age
FROM customers;

-- Revenue by city
SELECT c.city, 
SUM((o.price*o.quantity)-o.discount) AS total_revenue
FROM customers c
JOIN orders o
ON c.customer_id=o.customer_id
GROUP BY c.city;

-- Revenue by membership type
SELECT c.membership_type, 
SUM((o.price*o.quantity)-o.discount) AS total_revenue
FROM customers c
JOIN orders o
ON c.customer_id=o.customer_id
GROUP BY c.membership_type;

-- Revenue by category
SELECT category, 
SUM((price*quantity)-discount) AS total_revenue
FROM orders
GROUP BY category;

-- Quantity sold by category
SELECT category, 
SUM(quantity) AS total_quantity_sold
FROM orders
GROUP BY category;

-- Number of orders by city
SELECT c.city,
 COUNT(order_id) AS total_orders
FROM customers c
JOIN orders o
ON c.customer_id=o.customer_id
GROUP BY c.city;

-- Number of customers by membership type
SELECT membership_type,
 COUNT(customer_id) AS total_customers
FROM customers c
GROUP BY membership_type;

-- Top 5 customers by spending
SELECT c.customer_name, 
SUM((o.price*o.quantity)-o.discount) AS total_spending
FROM customers c
JOIN orders o
ON c.customer_id=o.customer_id
GROUP BY c.customer_name
ORDER BY total_spending DESC
LIMIT 5;

-- Lowest spending customers
SELECT c.customer_name, 
SUM((o.price*o.quantity)-o.discount) AS total_spending
FROM customers c
JOIN orders o
ON c.customer_id=o.customer_id
GROUP BY c.customer_name
ORDER BY total_spending
LIMIT 5;

-- Most expensive product ordered
SELECT product_name,
price
FROM orders
ORDER BY price DESC
LIMIT 1;

-- Cheapest product ordered
SELECT product_name,
price
FROM orders
ORDER BY price 
LIMIT 1;

-- Category generating highest revenue
SELECT category,
SUM((price*quantity)-discount) AS total_revenue
FROM orders
GROUP BY category
ORDER BY total_revenue DESC 
LIMIT 1;

-- Category generating lowest revenue
SELECT category,
SUM((price*quantity)-discount) AS total_revenue
FROM orders
GROUP BY category
ORDER BY total_revenue 
LIMIT 1;

-- Most frequently ordered product
SELECT  product_name, count(*) AS total_orders
FROM orders
GROUP BY product_name
ORDER BY total_orders DESC
LIMIT 1;

-- Average spending per customer
SELECT c.customer_name, 
ROUND(AVG((o.price*o.quantity)-o.discount),2) AS AVG_spending
FROM customers c
JOIN orders o
ON c.customer_id=o.customer_id
GROUP BY c.customer_name;

-- Customers with multiple order
SELECT c.customer_id,c.customer_name, 
COUNT(*) AS total_orders
FROM customers c
JOIN orders o
ON c.customer_id=o.customer_id
GROUP BY c.customer_id,c.customer_name
HAVING total_orders>1;

-- Monthly revenue trend
SELECT YEAR(order_date),MONTHNAME(order_date) AS Month_Name,
SUM((price*quantity)-discount) AS total_revenue
FROM orders 
GROUP BY Year(order_date),
Month(order_date),
 MONTHNAME(order_date)
order by Year(order_date),
Month(order_date),
 MONTHNAME(order_date);


-- Number of orders per month
SELECT YEAR(order_date),
MONTHNAME(order_date) AS Month_Name,
count(*) AS total_orders
FROM orders 
GROUP BY Year(order_date),
Month(order_date),
MONTHNAME(order_date)
order by Year(order_date),
Month(order_date);
 
-- Highest revenue month
SELECT YEAR(order_date) AS year,
MONTHNAME(order_date) AS Month_Name,
SUM((price*quantity)-discount)AS Total_Revenue
FROM orders 
GROUP BY Year(order_date),
MONTH(order_date),
MONTHNAME(order_date)
order by Total_Revenue Desc
LIMIT 1;


-- Running total revenue
SELECT 
SUM((price*quantity)-discount) OVER(ORDER BY order_date,order_id) AS RUNNING_TOTAL
FROM ORDERS;

-- calculate customer spending
WITH t AS
(
SELECT c.customer_id,
c.customer_name,
SUM((price*quantity)-discount) AS customer_spending
FROM customers c
JOIN orders o
ON c.customer_id=o.customer_id
GROUP BY c.customer_id,c.customer_name
ORDER BY c.customer_id
)
SELECT * 
FROM t;

-- CTE to find top spending customers
WITH t AS
(
SELECT c.customer_id,
c.customer_name,
SUM((price*quantity)-discount) AS customer_spending
FROM customers c
JOIN orders o
ON c.customer_id=o.customer_id
GROUP BY c.customer_id,c.customer_name
ORDER BY customer_spending DESC
)
SELECT * 
FROM t;

--  CTE for city revenue
WITH t AS
(
SELECT city,
SUM((price*quantity)-discount) AS total_revenue
FROM customers c
JOIN orders o
ON c.customer_id=o.customer_id
GROUP BY city
)
SELECT * 
FROM t;

-- Rank customers by spending
WITH t AS
(
SELECT c.customer_name,
SUM((price*quantity)-discount) AS total_spending
FROM customers c
JOIN orders o
ON c.customer_id=o.customer_id
group by c.customer_id,c.customer_name
)
Select *,
DENSE_RANK() OVER(ORDER BY total_spending desc)as rnk
from t;

-- Rank products within category
SELECT category,product_name,
dense_rank() over( partition by category order by price desc) as rnk
FROM orders; 

-- PARTITION BY category
-- Running revenue by month

SELECT 
    category,
    order_date,
    MONTHNAME(order_date)AS Month_name,
    (price * quantity - discount) AS revenue,
    SUM(price * quantity - discount) OVER (
        PARTITION BY category
        ORDER BY order_date
    ) AS running_revenue
FROM orders;

-- Row numbers for customer orders
Select c.customer_name,
o.product_name,
order_date,
row_number() over(partition by c.customer_id order by order_date,order_id)as rnk
from customers c
join orders o
on c.customer_id=o.customer_id;

-- Which membership type spends the most?
SELECT c.membership_type,
SUM((o.price * o.quantity )- o.discount)AS total_spending
from customers c
join orders o 
on c.customer_id=o.customer_id
group by c.membership_type
order by total_spending desc
limit 1;

 -- Do older customers spend more?
SELECT
CASE
    WHEN c.age > 45 THEN 'Old'
    WHEN c.age BETWEEN 30 AND 45 THEN 'Adult'
    ELSE 'Young'
END AS customer_age_category,
SUM((o.price * o.quantity) - o.discount) AS total_spending
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id
GROUP BY customer_age_category;


-- which city has highest average order value?
select c.city,
round(avg((o.price * o.quantity )- o.discount),2) AS avg_order_value
from customers c
join orders o 
on c.customer_id=o.customer_id
group by c.city
order by avg_order_value desc
limit 1;

-- Which category has highest average order value?
select category,
round(avg((price * quantity )- discount),2) AS avg_order_value
from orders 
group by category
order by avg_order_value desc
limit 1;

-- What percentage of total revenue comes from each category?
with t as
(
select category,
round(sum((price * quantity )- discount),2) AS TR_category
from orders 
group by category
),
t1 as(
select 
round(sum((price * quantity )- discount),2) AS total_revenue
from orders)
select category, round((TR_category/total_revenue)*100,2) as percentage
from t
cross join t1;

-- Top 3 customers in each city
WITH customer_spending AS (
    SELECT
        c.customer_id,
        c.customer_name,
        c.city,
        SUM((o.price * o.quantity) - o.discount) AS total_spending
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    GROUP BY
        c.customer_id,
        c.customer_name,
        c.city
),
ranked_customers AS (
    SELECT *,
           DENSE_RANK() OVER (
               PARTITION BY city
               ORDER BY total_spending DESC
           ) AS rnk
    FROM customer_spending
)
SELECT
    customer_id,
    customer_name,
    city,
    total_spending
FROM ranked_customers
WHERE rnk <= 3
ORDER BY city, rnk;

/*
Customer segmentation
Segment:
High spender
Medium spender
Low spender
*/
with customer_spending as
(
select c.customer_id,
c.customer_name,
c.city,
 SUM((o.price * o.quantity) - o.discount) AS total_spending
 from customers c
 join orders o
 on c.customer_id=o.customer_id
 group by c.customer_id,
 c.customer_name,
 c.city
)
select * ,
case
when total_spending>10000 then 'High Spender'
when total_spending between 5000 and 9999 then 'Medium Spender'
else 'Low Spender'
end as spending_category
from customer_spending






