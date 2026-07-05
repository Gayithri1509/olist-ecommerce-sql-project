create database ecommerce_db;
use ecommerce_db;
CREATE TABLE customers (
    customer_id VARCHAR(50) PRIMARY KEY,
    customer_unique_id VARCHAR(50),
    customer_zip_code INT,
    customer_city VARCHAR(50),
    customer_state VARCHAR(5)
);

CREATE TABLE products (
    product_id VARCHAR(50) PRIMARY KEY,
    product_category_name VARCHAR(100),
    product_name_length INT,
    product_description_length INT,
    product_photos_qty INT,
    product_weight_g INT,
    product_length_cm INT,
    product_height_cm INT,
    product_width_cm INT
);

CREATE TABLE sellers (
    seller_id VARCHAR(50) PRIMARY KEY,
    seller_zip_code INT,
    seller_city VARCHAR(50),
    seller_state VARCHAR(5)
);


CREATE TABLE orders (
    order_id VARCHAR(50) PRIMARY KEY,
    customer_id VARCHAR(50),
    order_status VARCHAR(20),
    order_purchase_timestamp DATETIME,
    order_approved_at DATETIME,
    order_delivered_carrier_date DATETIME,
    order_delivered_customer_date DATETIME,
    order_estimated_delivery_date DATETIME,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE order_items (
    order_id VARCHAR(50),
    order_item_id INT,
    product_id VARCHAR(50),
    seller_id VARCHAR(50),
    shipping_limit_date DATETIME,
    price DECIMAL(10,2),
    freight_value DECIMAL(10,2),
    PRIMARY KEY (order_id, order_item_id)
);

CREATE TABLE order_payments (
    order_id VARCHAR(50),
    payment_sequential INT,
    payment_type VARCHAR(20),
    payment_installments INT,
    payment_value DECIMAL(10,2),
    PRIMARY KEY (order_id, payment_sequential)
);

CREATE TABLE order_reviews (
    review_id VARCHAR(50),
    order_id VARCHAR(50),
    review_score INT,
    review_comment_title VARCHAR(100),
    review_comment_message TEXT,
    review_creation_date DATETIME,
    review_answer_timestamp DATETIME,
    PRIMARY KEY (review_id, order_id)
);

CREATE TABLE geolocation (
    geolocation_zip_code INT,
    geolocation_lat DECIMAL(18,15),
    geolocation_lng DECIMAL(18,15),
    geolocation_city VARCHAR(50),
    geolocation_state VARCHAR(5)
);

CREATE TABLE product_category_translation (
    product_category_name VARCHAR(100) PRIMARY KEY,
    product_category_name_english VARCHAR(100)
);
SET global local_infile=1;
show variables like 'local_infile';
select count(*) as total_rows from orders;
select *from orders limit 5;
select*from order_payments;

SELECT COUNT(*) FROM customers;
SELECT COUNT(*) FROM products;
SELECT COUNT(*) FROM sellers;
SELECT COUNT(*) FROM orders;
SELECT COUNT(*) FROM order_items;
SELECT COUNT(*) FROM order_payments;
SELECT COUNT(*) FROM order_reviews;
SELECT COUNT(*) FROM product_category_translation;

select *from orders limit 5;
select *from customers limit 5;
select *from order_payments limit 5;
select * from products limit 50000;
select round(sum(payment_value),2) as total_revenue from order_payments;
select count(distinct order_id) as total_orders from orders;
-- q1:
select max(payment_value) from 
order_payments where payment_value <
(select max(payment_value) from order_payments );

-- q2
select *from customers;
select *from orders;
select*from order_payments;
select customer_id  ,customer_state 
from customers
 join orders on customers.customer_id= orders.customer_id 
 join order_payments on orders.order_id= order_payments.order_id
 where order_payment.payment_value > 
  (select avg(payment_value) from order_paymemts) ;

-- q3
select  payment_value ,
count(*) as occurence
 from order_payments group by payment_value having count(*)>1 
 order by occurence asc;
 
 select payment_value  ,
 count(*)
 from order_payments group by payment_value having count(*) >2 
 order by payment_value desc limit 23000;
 
 -- q4 --finding dulpicates
 select* from order_reviews;
 select review_id ,count(*) from order_reviews group by
 review_id having count(*)>1;
 -- for deleting duplicates 
 
 SET SQL_SAFE_UPDATES = 0;
DELETE FROM order_reviews
WHERE review_id NOT IN (
    SELECT min_id FROM (
        SELECT min(review_id) AS min_id
        FROM order_reviews
        GROUP BY review_id
    ) AS temp
);
SET SQL_SAFE_UPDATES = 1;

-- q4
select * from sellers;
select *from order_items;

select  s.seller_id 
from sellers s 
left join order_items on o.order_id=s.order_id 
where o.seller_id =null;

-- q6 top 3 cust with total payments from each branch!!
select*from customers;
select*from orders;
select *from order_payments;

WITH ranked AS (
SELECT
c.customer_id,
c.customer_state,
SUM(op.payment_value) AS total_payment,
RANK() OVER (
PARTITION BY c.customer_state
ORDER BY SUM(op.payment_value) DESC)
 AS rnk
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
JOIN order_payments op ON op.order_id = o.order_id
GROUP BY c.customer_id, c.customer_state
)
SELECT * FROM ranked
WHERE rnk <= 3;

-- q7 Find customers who placed their first order in the last 30 days"

select*from customers;
select*from orders;

select c.customer_id,
c.customer_state ,
min(o.order_purchase_timestamp) as first_order from customers c 
join orders o on o.customer_id=c.customer_id group by  c.customer_id,
c.customer_state
-- having first_order >= current_date - interval 30 day ;
having min(o.order_purchase_timestamp) >= '2018-01-01';

-- q8 Calculate payment difference between each order and the average payment of its payment type
select*from order_payments;

select op.payment_type ,op.payment_value ,
avg(op.payment_value) over (partition by  payment_type) as avarage_type ,
 round( payment_value - AVG(payment_value)
  over (partition by payment_type) ,2)
 as difference 
 from order_payments op
ORDER BY payment_type;

-- q9 "Find orders whose payment value is above the overall average payment"
select *from order_payments
where payment_value>
(select avg(payment_value) as max_pay 
from order_payments);

-- q10Find customers who placed orders but belong to different state than their seller"**
select c.customer_id,
    c.customer_state,
    s.seller_state
     from customers c
     join orders o on o.customer_id = c.customer_id
     join order_items oi on oi.order_id = o.order_id
     join sellers s on s.seller_id = oi.seller_id
     where c.customer_state != s.seller_state;
     
     -- q11 "Find customers who have never placed an order"
     select c.customer_id
     from customers c
    left join orders o on c.customer_id = o.customer_id
     where o.customer_id is null;
     
-- q12 Display total payment amount for each customer
select c.customer_id,
round(sum(payment_value)) as total_pay
from customers c
join  orders o on o.customer_id=c.customer_id
join order_payments op on op.order_id=o.order_id
group by c.customer_id 
order by total_pay desc;

-- q13Find the customer with highest total purchase amount
select c.customer_id,
round(sum(payment_value)) as total_pay
from customers c
join  orders o on o.customer_id=c.customer_id
join order_payments op on op.order_id=o.order_id
group by c.customer_id 
order by total_pay desc
limit 1;

-- q14List orders placed in the last quarter (last 3 months
select *from orders 
where 
order_purchase_timestamp >= date_sub(2018-10-17 , interval 3 month);

select *from orders 
where 
order_purchase_timestamp >=
(select DATE_SUB(MAX(order_purchase_timestamp),interval 3 month)from orders);

-- q15"Find customers who placed orders in consecutive months
select distinct o1.customer_id
from orders o1
join orders o2 on o1.customer_id =o2.customer_id
and month(o2.order_purchase_timestamp)=
month(o1.order_purchase_timestamp) +
month(o2.order_purchase_timestamp)
and 
year(o2.order_purchase_timestamp) =
year(o1.order_purchase_timestamp);

-- q16Display customers who placed more than 3 orders"
select customer_id ,count(*) as order_count 
from orders o group by  o.customer_id having count(*) >3;

-- q17Find average payment value per customer

select c.customer_id ,
avg(op.payment_value) as avg_payment
from customers c
join orders o on o.customer_id = c.customer_id
join order_payments op on op.order_id=o.order_id
group by c.customer_id;

-- q18 "List products that have never been ordered"
select p.product_id ,
p.product_category_name
from products p 
left join order_items oi on oi.product_id=p.product_id where oi.product_id is null ;

-- q19 > **"Find customers who ordered the same product more than once"**
select o.customer_id,
    oi.product_id,
    COUNT(*) AS times
    from orders o 
    join order_items oi on oi.order_id=o.order_id 
    group by o.customer_id ,oi.product_id
    having count(*) >1 ;
    
    -- q20 Display month-over-month growth in number of orders
    
    with monthly_orders as( 
    select year(order_purchase_timestamp) as yearr,
    month(order_purchase_timestamp) as monthh,
    count(*) as total_orders
    from orders
    group by yearr,monthh
    )
    select yearr,monthh ,total_orders ,
    lag(total_orders) over(order by yearr,monthh )
    as prev_month_orders,
    (total_orders - LAG(total_orders) 
    OVER (ORDER BY yearr, monthh))
    AS growth from
     monthly_orders;

-- q21 Find products whose total sales are greater than average product sales
SELECT 
    oi.product_id,
    SUM(oi.price) AS total_sales
FROM order_items oi
GROUP BY oi.product_id
HAVING SUM(oi.price) > (
    SELECT AVG(product_total)
    FROM (
        SELECT 
            product_id,
            SUM(price) AS product_total
        FROM order_items
        GROUP BY product_id
    ) t
);

-- Q22. Display top 5 best-selling products by total revenue

select product_id ,sum(price) as total_revenue
 from order_items
group by product_id 
 order by  product_id desc
 limit 5;
 
 -- q23 "Find products with no photos (product_photos_qty is NULL or 0)"
 
select*from products;
select p.product_id,
   p.product_category_name,
    product_id,
    product_category_name,
    product_photos_qty from products p 
    where 
    product_photos_qty is null;
    
    -- Q24. Calculate running total of payments ordered by purchase date
    select o.order_id,
    o.order_purchase_timestamp,
    sum(payment_value) over(order by  o.order_purchase_timestamp desc
    )as running_total_payment 
    from orders o
    join order_payments op on op.order_id = o.order_id;
 
 -- q25 
 select  p.product_category_name
 from orders o 
 join customers c on o.customer_id =c.customer_id
 join order_items oi on o.order_id=oi.order_id
 join products p on p.product_id =oi.product_id 
 group by p.product_category_name having
 count(distinct c.customer_state)=
 (select count(distinct customer_state) from customers);
 
 -- q26 Display year-over-year comparison of total order revenue
 
 with yearly_revenue as(
 select YEAR(o.order_purchase_timestamp) AS year,
        SUM(op.payment_value) AS total_revenue
    FROM orders o
    JOIN order_payments op 
    ON o.order_id = op.order_id
    GROUP BY 
 o.order_purchase_timestamp )
 SELECT 
    year,
    total_revenue,
    LAG(total_revenue) OVER (ORDER BY year)
    AS prev_year_revenue,
    (total_revenue - LAG(total_revenue) 
    OVER (ORDER BY year)) AS growth
FROM yearly_revenue;

-- monthly
with monthly_revenue as(
 select month(o.order_purchase_timestamp) AS month,
        SUM(op.payment_value) AS total_revenue
    FROM orders o
    JOIN order_payments op 
    ON o.order_id = op.order_id
    GROUP BY 
 o.order_purchase_timestamp )
 SELECT 
    month,
    total_revenue,
    LAG(total_revenue) OVER (ORDER BY month)
    AS prev_year_revenue,
    (total_revenue - LAG(total_revenue) 
    OVER (ORDER BY month)) AS growth
FROM monthly_revenue;

-- q27 Find products whose total sales are declining month over month
 with monthly_sales as(select
    oi.product_id,
  year(o.order_purchase_timestamp) as year,
    month(o.order_purchase_timestamp) as month,
    sum(oi.price) as total_sales
    from order_items oi join orders o on oi.order_id=o.order_id
    group by   oi.product_id,year,month
    ),
    sales_with_lag as(
    select product_id,year,month ,total_sales ,
    lag(total_sales) over(partition by product_id order by year,month )
    as prev_month_sales from monthly_sales)
    select distinct product_id from sales_with_lag where total_sales<prev_month_sales;

-- q28 List products that appear in at least 10 different orders
SELECT product_id
FROM order_items
GROUP BY product_id
HAVING COUNT(DISTINCT order_id) >= 10;

-- Q29. Find product category with highest total revenue
SELECT 
    p.product_category_name,
    SUM(oi.price) AS total_revenue
FROM order_items oi
JOIN products p 
    ON oi.product_id = p.product_id
GROUP BY p.product_category_name
ORDER BY total_revenue DESC
LIMIT 1;

-- Q30. Display products never sold in a specific state (e.g., 'SP')

SELECT p.product_id
FROM products p
WHERE p.product_id NOT IN (
    SELECT DISTINCT oi.product_id
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE c.customer_state = 'SP'
);

-- Q31. Find gaps in sequence of order_item_id within each order
SELECT 
    oi1.order_id,
    oi1.order_item_id AS current_item,
    oi1.order_item_id + 1 AS missing_item
FROM order_items oi1
WHERE NOT EXISTS (
    SELECT 1
    FROM order_items oi2
    WHERE oi1.order_id = oi2.order_id
      AND oi2.order_item_id = oi1.order_item_id + 1
);
-- using lead
SELECT 
    order_id,
    order_item_id,
    LEAD(order_item_id) OVER (
        PARTITION BY order_id
        ORDER BY order_item_id
    ) AS next_item
FROM order_items;

-- using lead and not null
SELECT 
    order_id,
    order_item_id AS current_item,
    order_item_id + 1 AS missing_item
FROM (
    SELECT 
        order_id,
        order_item_id,
        LEAD(order_item_id) OVER (
            PARTITION BY order_id
            ORDER BY order_item_id
        ) AS next_item
    FROM order_items
) t
WHERE next_item IS NOT NULL
AND next_item != order_item_id + 1;
-- q32 Find median order value
select avg(payment_value) AS median_value
FROM (
select payment_value ,
row_number() over(order by payment_value) as rn,
count(*) over() as total_count
from order_payments) order_payments
where rn in( (total_count +1 )/2,
(total_count +2 )/2);

-- q33 Find top 3 customers who spent the most money
SELECT 
    o.customer_id,
    SUM(op.payment_value) AS total_spent
FROM orders o
JOIN order_payments op 
    ON o.order_id = op.order_id
GROUP BY o.customer_id
ORDER BY total_spent DESC
LIMIT 3;

-- q34 Rank customers based on total spending
select sum(op.payment_value)
as total_spent,
rank()over(order by sum(op.payment_value)desc) as 
 rank_position
 from orders o join order_payments op 
    ON o.order_id = op.order_id
GROUP BY o.customer_id;

-- q35 Calculate cumulative revenue per customer over time
SELECT 
    o.customer_id,
    o.order_purchase_timestamp,
    op.payment_value,
    SUM(op.payment_value) OVER (
        PARTITION BY o.customer_id
        ORDER BY o.order_purchase_timestamp ,o.order_id
    ) AS cumulative_revenue
FROM orders o JOIN order_payments op 
ON o.order_id = op.order_id;

-- q36 Find customers whose cumulative spending exceeded a threshold (e.g., 1000)
WITH customer_spending AS (
SELECT 
        o.customer_id,
        o.order_purchase_timestamp,
        SUM(op.payment_value) OVER (
            PARTITION BY o.customer_id
            ORDER BY o.order_purchase_timestamp, o.order_id
        ) AS cumulative_revenue
    FROM orders o
    JOIN order_payments op 
        ON o.order_id = op.order_id
)SELECT 
    customer_id,
    order_purchase_timestamp,
    cumulative_revenue
FROM (
    SELECT *,
        LAG(cumulative_revenue) OVER (
            PARTITION BY customer_id
            ORDER BY order_purchase_timestamp
        ) AS prev_revenue
    FROM customer_spending
) t
WHERE cumulative_revenue > 1000
AND (prev_revenue IS NULL OR prev_revenue <= 1000);

-- Q38. Find longest consecutive purchase streak per customer
WITH ordered_dates AS (
    SELECT 
        customer_id,
        DATE(order_purchase_timestamp) AS order_date,
        ROW_NUMBER() OVER (
            PARTITION BY customer_id 
            ORDER BY DATE(order_purchase_timestamp)
        ) AS rn
    FROM orders
),
grouped AS (
    SELECT 
        customer_id,
        order_date,
        DATE_SUB(order_date, INTERVAL rn DAY) AS grp
    FROM ordered_dates
),
streaks AS (
    SELECT 
        customer_id,
        grp,
        COUNT(*) AS streak_length
    FROM grouped
    GROUP BY customer_id, grp
)
SELECT 
    customer_id,
    MAX(streak_length) AS longest_streak
FROM streaks
GROUP BY customer_id;

-- q39 customers whose purchase was incresing

WITH ordered_data AS (
    SELECT 
        o.customer_id,
        o.order_purchase_timestamp,
        op.payment_value,

        LAG(op.payment_value) OVER (
            PARTITION BY o.customer_id
            ORDER BY o.order_purchase_timestamp
        ) AS prev_payment
    FROM orders o
    JOIN order_payments op 
        ON o.order_id = op.order_id
),

check_increasing AS (
    SELECT 
        customer_id,
        CASE 
            WHEN payment_value > prev_payment OR prev_payment IS NULL 
            THEN 1
            ELSE 0
        END AS is_increasing
    FROM ordered_data
)

SELECT 
    customer_id
FROM check_increasing
GROUP BY customer_id
HAVING MIN(is_increasing) = 1;

-- q40Find customers whose spending is strictly increasing for at least 3 consecutive orders
WITH base AS (
    SELECT 
        o.customer_id,
        o.order_purchase_timestamp,
        op.payment_value,

        LAG(op.payment_value) OVER (
            PARTITION BY o.customer_id
            ORDER BY o.order_purchase_timestamp
        ) AS prev_payment
    FROM orders o
    JOIN order_payments op 
        ON o.order_id = op.order_id
),

flagged AS (
    SELECT *,
        CASE 
            WHEN payment_value > prev_payment THEN 1
            ELSE 0
        END AS is_increasing
    FROM base
),

grp_data AS (
    SELECT *,
        CAST(
            ROW_NUMBER() OVER (
                PARTITION BY customer_id 
                ORDER BY order_purchase_timestamp
            ) AS SIGNED
        )
        -
        CAST(
            ROW_NUMBER() OVER (
                PARTITION BY customer_id, is_increasing 
                ORDER BY order_purchase_timestamp
            ) AS SIGNED
        ) AS grp
    FROM flagged
),

streaks AS (
    SELECT 
        customer_id,
        grp,
        COUNT(*) AS streak_length
    FROM grp_data
    WHERE is_increasing = 1
    GROUP BY customer_id, grp
)

SELECT DISTINCT customer_id
FROM streaks
WHERE streak_length >= 3;

-- q41 Find customers who made their first purchase in each month
SELECT *
FROM (
    SELECT 
        customer_id,
        order_purchase_timestamp,
        MONTH(order_purchase_timestamp) AS month,
        ROW_NUMBER() OVER (
            PARTITION BY MONTH(order_purchase_timestamp)
            ORDER BY order_purchase_timestamp
        ) AS rn
    FROM orders
) t
WHERE rn = 1;

-- q42 Top selling product in each month
WITH monthly_sales AS (
    SELECT 
        oi.product_id,
        MONTH(o.order_purchase_timestamp) AS month,
        SUM(oi.price) AS total_sales
    FROM orders o
    JOIN order_items oi 
        ON o.order_id = oi.order_id
    GROUP BY 
        oi.product_id, 
        MONTH(o.order_purchase_timestamp)
)
SELECT 
    product_id,
    month,
    total_sales
FROM (
    SELECT 
        product_id,
        month,
        total_sales,
        ROW_NUMBER() OVER (
            PARTITION BY month
            ORDER BY total_sales DESC
        ) AS rn
    FROM monthly_sales
) t
WHERE rn = 1;

-- q43 Customers who spent more than their previous order
WITH base AS (
    SELECT 
        o.customer_id,
        o.order_purchase_timestamp,
        op.payment_value,

        LAG(op.payment_value) OVER (
            PARTITION BY o.customer_id
            ORDER BY o.order_purchase_timestamp
        ) AS prev_payment
    FROM orders o
    JOIN order_payments op 
        ON o.order_id = op.order_id
)
select distinct customer_id from base where payment_value>prev_payment;

-- q44 Customers who made multiple orders on the same day
SELECT DISTINCT
    customer_id,
    DATE(order_purchase_timestamp) AS order_date,
    COUNT(*) AS order_count
FROM orders
GROUP BY 
    customer_id,
    DATE(order_purchase_timestamp)
HAVING COUNT(*) > 1;
-- q45 Customers who never made a purchase
SELECT 
    c.customer_id
FROM customers c
LEFT JOIN orders o 
    ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;

-- Q46 Customers who purchased in EVERY month 
select customer_id
 from orders group by customer_id having 
 count(distinct month(order_purchase_timestamp)) 
    =( select count(distinct month(order_purchase_timestamp))
    from orders);
 
 -- q47 Customers who made ONLY one purchase ever
 SELECT 
    customer_id
FROM orders
GROUP BY customer_id
HAVING COUNT(order_id) = 1;

-- q48Customers who made their LAST purchase recently (latest order)
-- “Pick customers whose last order = global last order”

SELECT 
    customer_id
FROM orders
GROUP BY customer_id
HAVING MAX(order_purchase_timestamp) = (
    SELECT MAX(order_purchase_timestamp)
    FROM orders
);

-- q49 Customers whose total spending is above average spending
WITH customer_spending AS (
    SELECT 
        o.customer_id,
        SUM(op.payment_value) AS total_spent
    FROM orders o
    JOIN order_payments op 
        ON o.order_id = op.order_id
    GROUP BY o.customer_id
)
SELECT 
    customer_id,
    total_spent
FROM customer_spending
WHERE total_spent > (
    SELECT AVG(total_spent)
    FROM customer_spending
);
 -- q50 
 WITH base AS (
    SELECT 
        o.customer_id,
        o.order_purchase_timestamp,
        op.payment_value,
        date( o.order_purchase_timestamp),
        LAG(op.payment_value) OVER (
            PARTITION BY o.customer_id
            ORDER BY o.order_purchase_timestamp
        ) AS prev_payment
    FROM orders o
    JOIN order_payments op 
        ON o.order_id = op.order_id
),

flagged AS (
    SELECT *,
        CASE 
            WHEN payment_value > prev_payment THEN 1
            ELSE 0
        END AS is_increasing
    FROM base
)

SELECT customer_id
FROM flagged
WHERE prev_payment IS NOT NULL
GROUP BY customer_id
HAVING MIN(is_increasing) = 1;

-- q51 Customers who have NOT placed any order in the last 6 months
SELECT customer_id
FROM orders
GROUP BY customer_id
HAVING MAX(order_purchase_timestamp) < 
(
    SELECT MAX(order_purchase_timestamp) FROM orders
) - INTERVAL 6 MONTH;

 -- q52customers who purchased in consective months 
 WITH monthly_orders AS (
    SELECT 
        customer_id,
        YEAR(order_purchase_timestamp) AS yr,
        MONTH(order_purchase_timestamp) AS mn,
        (YEAR(order_purchase_timestamp) * 12 + MONTH(order_purchase_timestamp)) 
        AS month_val
    FROM orders
    GROUP BY 
        customer_id, 
        YEAR(order_purchase_timestamp), 
        MONTH(order_purchase_timestamp)
),
lag_data AS (
    SELECT 
        customer_id,
        month_val,
        LAG(month_val) OVER (
            PARTITION BY customer_id
            ORDER BY month_val
        ) AS prev_month_val
    FROM monthly_orders
)

SELECT DISTINCT customer_id
FROM lag_data
WHERE month_val - prev_month_val = 1;

-- q53 customers whose purchase is also therir only purcahse

SELECT customer_id
FROM orders
GROUP BY customer_id
HAVING MIN(order_purchase_timestamp) = MAX(order_purchase_timestamp);

-- q54 find the longest streak with consective days with orders placed
with distinct_date as(
select distinct date
(order_purchase_timestamp) as order_dates ,customer_id
 from orders),
 
 numbered as(
 select  customer_id ,order_dates ,
 row_number() over( PARTITION BY customer_id order by order_dates) as rn from
 distinct_date),
 
 grouped as(select customer_id, order_dates, order_dates-interval rn day as grp
 from numbered)
 
 select customer_id,
 max(streak_length) as longest_streak from
 (
 select customer_id,
 grp ,count(*)
 as streak_length from grouped group by customer_id ,grp)t group by customer_id; 
-- customers with their total orders--
SELECT 
    customer_id,
    COUNT(*) AS total_orders,
    COUNT(DISTINCT DATE(order_purchase_timestamp)) AS distinct_days
FROM orders
GROUP BY customer_id
ORDER BY distinct_days DESC;

-- 54 customers placed orders on same date
select date(order_purchase_timestamp) as order_date,
group_concat(distinct customer_id) as customers from orders
group by order_date having count(distinct customer_id)>1;

-- 56 customers retaintation month over month

with montly_retain as(
select distinct c.customer_unique_id,
      year(order_purchase_timestamp) as yr,
     month(order_purchase_timestamp) as mn from orders o
     join customers c on o.customer_id=c.customer_id),
retention as(
     select a.yr,a.mn,
    count(DISTINCT  a.customer_unique_id)as total_customers,
     count(distinct b.customer_unique_id)as retained_customers
from montly_retain a left join montly_retain b on 
a.customer_unique_id=b.customer_unique_id
and (a.yr*12 +a.mn+1)=(b.yr*12+b.mn)
 group by a.yr,a.mn)
 
 select yr,mn,retained_customers,total_customers,
 retained_customers*1.0/total_customers as retention_rate from retention order by yr,mn;
 -- “The retention rate is extremely low, indicating that most customers are one-time buyers and the business may need strategies to improve repeat purchases.”
 
 -- 57 Find first and last order date for each customer
select distinct c.customer_unique_id,
max(o.order_purchase_timestamp) as last_order,
min(o.order_purchase_timestamp) as first_odrer from 
orders o join customers c
on c.customer_id=o.customer_id
group by customer_unique_id
 order by customer_unique_id ;
 
 -- 58 Display pivot table of total payments by product category and month
 SELECT 
 YEAR(o.order_purchase_timestamp) AS yr,
    p.product_category_name,

    SUM(CASE WHEN MONTH(o.order_purchase_timestamp) = 1 THEN op.payment_value ELSE 0 END) AS Jan,
    SUM(CASE WHEN MONTH(o.order_purchase_timestamp) = 2 THEN op.payment_value ELSE 0 END) AS Feb,
    SUM(CASE WHEN MONTH(o.order_purchase_timestamp) = 3 THEN op.payment_value ELSE 0 END) AS Mar,
    SUM(CASE WHEN MONTH(o.order_purchase_timestamp) = 4 THEN op.payment_value ELSE 0 END) AS Apr,
    SUM(CASE WHEN MONTH(o.order_purchase_timestamp) = 5 THEN op.payment_value ELSE 0 END) AS May,
    SUM(CASE WHEN MONTH(o.order_purchase_timestamp) = 6 THEN op.payment_value ELSE 0 END) AS Jun,
    SUM(CASE WHEN MONTH(o.order_purchase_timestamp) = 7 THEN op.payment_value ELSE 0 END) AS Jul,
    SUM(CASE WHEN MONTH(o.order_purchase_timestamp) = 8 THEN op.payment_value ELSE 0 END) AS Aug,
    SUM(CASE WHEN MONTH(o.order_purchase_timestamp) = 9 THEN op.payment_value ELSE 0 END) AS Sep,
    SUM(CASE WHEN MONTH(o.order_purchase_timestamp) = 10 THEN op.payment_value ELSE 0 END) AS Oct,
    SUM(CASE WHEN MONTH(o.order_purchase_timestamp) = 11 THEN op.payment_value ELSE 0 END) AS Nov,
    SUM(CASE WHEN MONTH(o.order_purchase_timestamp) = 12 THEN op.payment_value ELSE 0 END) AS 'Dec'
FROM orders o
JOIN order_items oi 
    ON o.order_id = oi.order_id
JOIN products p 
    ON oi.product_id = p.product_id
JOIN order_payments op 
    ON o.order_id = op.order_id

GROUP BY yr,p.product_category_name
ORDER BY p.product_category_name;

-- 59 Find customers who placed orders in Q1 but NOT in Q2
select distinct c.customer_unique_id from 
orders o join customers c on 
o.customer_id =c.customer_id where 
 month(o.order_purchase_timestamp) in (1,2,3) 
and
   c.customer_unique_id not in
   (select distinct c2.customer_unique_id 
    FROM orders o2
    JOIN customers c2 
        ON o2.customer_id = c2.customer_id
    WHERE MONTH(o2.order_purchase_timestamp) IN (4, 5, 6)
);

-- 60 Calculate cumulative sum of payments partitioned by payment type
select payment_type , 
sum(payment_value) 
over(partition by payment_type order by order_id )as cumuative_pays , 
order_id 
from order_payments;

-- year wise totalpays
SELECT 
    op.payment_type,
    op.order_id,
    YEAR(o.order_purchase_timestamp) AS yr,
    op.payment_value,

    SUM(op.payment_value) OVER (
        PARTITION BY op.payment_type, YEAR(o.order_purchase_timestamp)
        ORDER BY o.order_purchase_timestamp
    ) AS cumulative_sum

FROM order_payments op
JOIN orders o 
    ON op.order_id = o.order_id;
    
 -- 61.Find all customer cities that contain numbers in their name
 SELECT DISTINCT customer_city
FROM customers
WHERE customer_city REGEXP '[0-9]';   

-- 62.Extract state code from customer_state and count customers per state

SELECT 
    customer_state,
    COUNT(DISTINCT customer_unique_id) AS total_customers
FROM customers
GROUP BY customer_state;

-- 63.seller cities that contains numbers in thier names

SELECT DISTINCT seller_city
FROM sellers
WHERE seller_city REGEXP '[0-9]';

-- 64.Split product_category_name into words (first word and rest)

select product_category_name,
substring_index(product_category_name,'_',1) as first_word,
substring(product_category_name,length(substring_index(product_category_name,'_',1)) +2)
as last_word 
from products;

-- 65.Find top 3 customers by total payment in each state
WITH customer_payments AS (
    SELECT
        c.customer_unique_id,
        c.customer_state,
        SUM(op.payment_value) AS total_payment
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_payments op
        ON o.order_id = op.order_id
    GROUP BY
        c.customer_unique_id,
        c.customer_state
)

SELECT
    customer_unique_id,
    customer_state,
    total_payment,

    RANK() OVER (
        PARTITION BY customer_state
        ORDER BY total_payment DESC
    ) AS rnk

FROM customer_payments;

-- 66.Find the percentage contribution of each payment type to total revenue
SELECT
    payment_type,
    SUM(payment_value) AS type_revenue,

    (SUM(payment_value) * 100.0 /
        (SELECT SUM(payment_value)
         FROM order_payments)
    ) AS percentage_contribution

FROM order_payments
GROUP BY payment_type
ORDER BY percentage_contribution DESC;

-- 67.Find customers who placed orders in all available months

SELECT
    c.customer_unique_id
FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
GROUP BY
    c.customer_unique_id
HAVING
    COUNT(DISTINCT MONTH(o.order_purchase_timestamp))
    =
    (
        SELECT COUNT(DISTINCT MONTH(order_purchase_timestamp))
        FROM orders
    );
    
    -- 68.Calculate the actual number of days between order purchase and deliver
    
    SELECT
    order_id,
    order_purchase_timestamp,
    order_delivered_customer_date,

    DATEDIFF(
        order_delivered_customer_date,
        order_purchase_timestamp
    ) AS delivery_days

FROM orders
WHERE order_delivered_customer_date IS NOT NULL;

-- 69.Find the busiest hour of the day for order placement

SELECT
    HOUR(order_purchase_timestamp) AS order_hour,
    COUNT(*) AS total_orders
FROM orders
GROUP BY order_hour
ORDER BY total_orders DESC
LIMIT 1;

-- 70 .Display the orders grouped by fiscal quarter

SELECT
    QUARTER(order_purchase_timestamp) AS fiscal_quarter,
    COUNT(*) AS total_orders
FROM orders
GROUP BY fiscal_quarter
ORDER BY fiscal_quarter;


-- 71 .Find customers whose first order anniversary is in current month

SELECT
    c.customer_unique_id,
    MIN(o.order_purchase_timestamp) AS first_order_date
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
GROUP BY
    c.customer_unique_id
HAVING
    MONTH(MIN(o.order_purchase_timestamp))
    =
    MONTH(CURDATE());
    
    -- 72 Find Nth highest payment value without using LIMIT
    
SELECT DISTINCT payment_value
FROM order_payments p1
WHERE 1 = (
    SELECT COUNT(DISTINCT p2.payment_value)
    FROM order_payments p2
    WHERE p2.payment_value > p1.payment_value
);

-- 73.CREATE OR REPLACE VIEW order_reviews_cleaned AS
SELECT
    review_id,
    order_id,
    review_score,
   COALESCE(review_comment_title,'No Title Provided') AS review_comment_title,
COALESCE(review_comment_message,'No Comment Provided') AS review_comment_message,
    review_creation_date,
    review_answer_timestamp
FROM order_reviews;

-- 74 .CREATE OR REPLACE VIEW products_cleaned AS
SELECT
    product_id,
    COALESCE(NULLIF(TRIM(product_category_name),''),'uncategorized') AS product_category_name,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm
FROM products;
-- REPLACE ONLY NULL
SELECT
    product_id,
    COALESCE(product_category_name,'uncategorized') AS product_category_name,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm
FROM products;


-- 74.FIND DUPLICATE REVIEWS

WITH ranked_reviews AS (
SELECT
    review_id,
    order_id,
    review_creation_date,
    ROW_NUMBER() OVER(
        PARTITION BY review_id
        ORDER BY review_creation_date DESC
    ) AS rn
FROM order_reviews
)
SELECT *
FROM ranked_reviews
WHERE rn > 1;

-- 75.check for order_items pointing to a product that doesnt even exist
select oi.order_id ,oi.product_id
from order_items oi
left join products p on oi.product_id=p.product_id
where p.product_id is null;

-- q76 same check but for seller_id this time (fixing my earlier broken query above)
select oi.order_id ,oi.seller_id
from order_items oi
left join sellers s on oi.seller_id=s.seller_id
where s.seller_id is null;

-- 77 standardize state columns , some are lowercase some have spaces
update customers set customer_state = upper(trim(customer_state));
update sellers set seller_state = upper(trim(seller_state));

-- q78 find outlier prices in order_items using IQR logic (mysql doesnt have percentile_cont so approximating)
with ranked_price as(
select price ,
percent_rank() over(order by price) as pct
from order_items),

quart as(
select
max(case when pct<=0.25 then price end) as q1,
max(case when pct<=0.75 then price end) as q3
from ranked_price)

select oi.order_id ,oi.product_id ,oi.price
from order_items oi , quart q
where oi.price > q.q3+1.5*(q.q3-q.q1)
or oi.price < q.q1-1.5*(q.q3-q.q1);

-- 79 bucket customers into high/medium/low spenders using ntile
with cust_total as(
select c.customer_unique_id ,
sum(op.payment_value) as total_spend
from customers c
join orders o on o.customer_id=c.customer_id
join order_payments op on op.order_id=o.order_id
group by c.customer_unique_id)

select customer_unique_id ,total_spend,
case ntile(3) over(order by total_spend desc)
when 1 then 'High'
when 2 then 'Medium'
else 'Low'
end as spend_tier
from cust_total;

-- q80 RFM -recency frequency monetary segmentation
with rfm as(
select c.customer_unique_id,
datediff((select max(order_purchase_timestamp) from orders), max(o.order_purchase_timestamp)) as recency,
count(distinct o.order_id) as frequency,
sum(op.payment_value) as monetary
from customers c
join orders o on o.customer_id=c.customer_id
join order_payments op on op.order_id=o.order_id
group by c.customer_unique_id)

select *,
ntile(4) over(order by recency asc) as r_score,
ntile(4) over(order by frequency desc) as f_score,
ntile(4) over(order by monetary desc) as m_score
from rfm;

-- 81. find % of orders that got delivered later than the estimated date
select
count(*) as total_delivered,
sum(case when order_delivered_customer_date>order_estimated_delivery_date then 1 else 0 end) as late_orders,
round(sum(case when order_delivered_customer_date>order_estimated_delivery_date then 1 else 0 end)*100.0/count(*),2) as pct_late
from orders
where order_delivered_customer_date is not null;

-- q82 does late delivery actually hurt review score? checking avg score for late vs on time
select
case when order_delivered_customer_date>order_estimated_delivery_date then 'Late' else 'On Time' end as status,
round(avg(r.review_score),2) as avg_score,
count(*) as total
from orders o
join order_reviews r on o.order_id=r.order_id
where o.order_delivered_customer_date is not null
group by status;

-- 83 top 10 sellers ranked by revenue with their avg review score
select s.seller_id ,s.seller_state,
count(distinct oi.order_id) as total_orders,
round(sum(oi.price),2) as revenue,
round(avg(r.review_score),2) as avg_review
from sellers s
join order_items oi on s.seller_id=oi.seller_id
left join order_reviews r on oi.order_id=r.order_id
group by s.seller_id ,s.seller_state
order by revenue desc
limit 10;

-- q84 finally using the geolocation table - customer count per state
select g.geolocation_state ,
count(distinct c.customer_unique_id) as total_customers
from customers c
join geolocation g on c.customer_zip_code=g.geolocation_zip_code
group by g.geolocation_state
order by total_customers desc;

-- 85. avg delivery days per state (slowest regions to get their orders)
select c.customer_state,
round(avg(datediff(o.order_delivered_customer_date,o.order_purchase_timestamp)),1) as avg_delivery_days
from orders o
join customers c on o.customer_id=c.customer_id
where o.order_delivered_customer_date is not null
group by c.customer_state
order by avg_delivery_days desc;

