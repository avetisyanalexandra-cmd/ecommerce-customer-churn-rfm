-- E-commerce Customer RFM Segmentation Query
WITH customer_orders AS (
    SELECT 
        customer_id,
        MAX(order_date) AS last_order_dist,
        COUNT(DISTINCT order_id) AS frequency,
        SUM(total_price) AS monetary
    FROM ecom_sales_data
    GROUP BY customer_id
),
rfm_scores AS (
    SELECT 
        customer_id,
        NTILE(5) OVER (ORDER BY last_order_dist ASC) AS r_score,
        NTILE(5) OVER (ORDER BY frequency DESC) AS f_score,
        NTILE(5) OVER (ORDER BY monetary DESC) AS m_score
    FROM customer_orders
)
SELECT 
    customer_id,
    r_score, f_score, m_score,
    CASE 
        WHEN r_score >= 4 AND f_score >= 4 THEN 'Champions'
        WHEN r_score <= 2 AND f_score >= 3 THEN 'At Risk / About to Sleep'
        ELSE 'Regular Customers'
    END AS customer_segment
FROM rfm_scores;
