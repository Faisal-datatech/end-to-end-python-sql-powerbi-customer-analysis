-- ==========================================================
-- Customer Shopping Behavior Analysis
-- SQL Business Questions
-- ==========================================================

-- View all customer data
SELECT * FROM customer;

-- ==========================================================
-- Q1. What is the total revenue for male and female customers?
-- ==========================================================
SELECT
    gender,
    SUM(purchase_amount) AS total_revenue
FROM customer
GROUP BY gender;

-- ==========================================================
-- Q2. Which customers used a discount and spent more than the average purchase amount?
-- ==========================================================
SELECT
    customer_id,
    purchase_amount
FROM customer
WHERE discount_applied = 'Yes'
AND purchase_amount >= (
    SELECT AVG(purchase_amount)
    FROM customer
);

-- ==========================================================
-- Q3. Which 5 products have the highest average review rating?
-- ==========================================================
SELECT
    item_purchased,
    ROUND(AVG(review_rating), 2) AS average_rating
FROM customer
GROUP BY item_purchased
ORDER BY AVG(review_rating) desc
LIMIT 5;
-- ==========================================================
-- Q4. Compare the average purchase amount for Standard and Express shipping.
-- ==========================================================
SELECT
    shipping_type,
    ROUND(AVG(purchase_amount), 2) AS average_purchase
FROM customer
WHERE shipping_type IN ('Standard', 'Express')
GROUP BY shipping_type;

-- ==========================================================
-- Q5. Do subscribed customers spend more than non-subscribers?
-- ==========================================================
SELECT
    subscription_status,
    COUNT(customer_id) AS total_customers,
    ROUND(AVG(purchase_amount), 2) AS average_spend,
    ROUND(SUM(purchase_amount), 2) AS total_revenue
FROM customer
GROUP BY subscription_status
ORDER BY total_revenue DESC;

-- ==========================================================
-- Q6. Which 5 products have the highest discount usage?
-- ==========================================================
SELECT
    item_purchased,
    ROUND(
        100.0 * SUM(CASE WHEN discount_applied = 'Yes' THEN 1 ELSE 0 END) / COUNT(*),
        2
    ) AS discount_percentage
FROM customer
GROUP BY item_purchased
ORDER BY discount_percentage DESC
LIMIT 5;

-- ==========================================================
-- Q7. Divide customers into New, Returning, and Loyal groups.
-- ==========================================================
WITH customer_segment AS (
    SELECT
        customer_id,
        previous_purchases,
        CASE
            WHEN previous_purchases = 1 THEN 'New'
            WHEN previous_purchases BETWEEN 2 AND 10 THEN 'Returning'
            ELSE 'Loyal'
        END AS customer_type
    FROM customer
)

SELECT
    customer_type,
    COUNT(*) AS total_customers
FROM customer_segment
GROUP BY customer_type;

-- ==========================================================
-- Q8. Find the top 3 most purchased products in each category.
-- ==========================================================
WITH product_rank AS (
    SELECT
        category,
        item_purchased,
        COUNT(customer_id) AS total_orders,
        ROW_NUMBER() OVER (
            PARTITION BY category
            ORDER BY COUNT(customer_id) DESC
        ) AS product_rank
    FROM customer
    GROUP BY category, item_purchased
)

SELECT
    category,
    product_rank,
    item_purchased,
    total_orders
FROM product_rank
WHERE product_rank <= 3;

-- ==========================================================
-- Q9. Are repeat customers (more than 5 previous purchases) subscribed?
-- ==========================================================
SELECT
    subscription_status,
    COUNT(customer_id) AS repeat_customers
FROM customer
WHERE previous_purchases > 5
GROUP BY subscription_status;

-- ==========================================================
-- Q10. What is the total revenue from each age group?
-- ==========================================================
SELECT
    age_group,
    SUM(purchase_amount) AS total_revenue
FROM customer
GROUP BY age_group
ORDER BY total_revenue DESC;