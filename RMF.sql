with rfm as(
SELECT 
    c.customer_unique_id,
    DATEDIFF('2018-12-31', MAX(o.order_purchase_timestamp)) AS recency,
    COUNT(DISTINCT o.order_id) AS frequency,
    SUM(p.payment_value) AS monetary
FROM orders o
JOIN order_payments p
    ON o.order_id = p.order_id
JOIN customers c
    ON o.customer_id = c.customer_id
GROUP BY c.customer_unique_id
ORDER BY monetary DESC
),

rfm_score as(
select *,
   NTILE(5) OVER (ORDER BY recency ASC) AS r_score,
    NTILE(5) OVER (ORDER BY frequency DESC) AS f_score,
    NTILE(5) OVER (ORDER BY monetary DESC) AS m_score
    from rfm)
  
  
SELECT
    segment,
    COUNT(*) AS total_customer,
    SUM(monetary) AS total_monetary
FROM (
    SELECT *,
        CONCAT(r_score, f_score, m_score) AS rfm_score,
        CASE
            WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4 THEN 'VIP'
            WHEN f_score >= 3 AND m_score >= 3 THEN 'Loyal'
            WHEN r_score <= 2 THEN 'Churn Risk'
            WHEN r_score >= 4 AND f_score <= 2 THEN 'New Customer'
            ELSE 'Regular'
        END AS segment
    FROM rfm_score
) t
GROUP BY segment
ORDER BY total_customer DESC;
    
    

