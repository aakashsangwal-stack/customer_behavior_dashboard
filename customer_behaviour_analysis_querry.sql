CREATE DATABASE shopping_analysis;
USE shopping_analysis;
select * from customer_data limit 20;

#Q1. What is the total revenue genrated by male vs female customer.
create view total_revenue_male_vs_female as
select gender, sum(purchase_amount_usd) as revenue 
from customer_data
group by gender;  
select * from total_revenue_male_vs_female;

#Q2. whixh customer used a discount but still spent more than the average purchase amount.
select customer_id ,purchase_amount_usd
from customer_data
where discount_applied = 'yes' and purchase_amount_usd >= (select avg(purchase_amount_usd) from customer_data);

#Q3. which are the top 5 product with the highest average review rating?
select item_purchased, ROUND(avg(review_rating),2) as "Average Product"
from customer_data
group by item_purchased
order by avg(review_rating)desc
limit 5;

#Q4. Compare the average purchase amount between standard and express shipping?
select shipping_type,
Round(avg(purchase_amount_usd),2)
from customer_data
where shipping_type in ('standard','express')
group by shipping_type;

#Q5. do subscribed customer spend more ? compare average and total revenue between subcribe and non subscribe?
SELECT subscription_status,
       COUNT(customer_id) AS total_customers,
       ROUND(AVG(purchase_amount_usd),2) AS avg_spend,
       ROUND(SUM(purchase_amount_usd),2) AS total_revenue
FROM customer_data
GROUP BY subscription_status
ORDER BY total_revenue DESC;

#Q6. which 5 product have the higgest percentage of purchase with discount applied?
 select item_purchased,
 round(sum(case when discount_applied = 'yes'then 1 else 0 end)/count(*) * 100,2) discount_rate
 from customer_data
 group by item_purchased
 order by discount_rate desc
 limit 5;
 
 #Q7. segment customer into ne returning and loyal based on their total number of previous purchase and show the count of each segment ?
 with customer_type as (
 select customer_id, 
 previous_purchases,
 case 
 when previous_purchases = 1 then 'New'
 when previous_purchases between 2 and 10 then 'Returning'
 else 'Loyal'
 end AS customer_segment
 from customer_data
 )
select customer_segment , count(*) as "Number of Customers"
from customer_type
group by customer_segment;

#Q8. What are the top 3 most purchased products within each category?

WITH item_counts AS (
    SELECT category,
           item_purchased,
           COUNT(customer_id) AS total_orders,

           ROW_NUMBER() OVER(
               PARTITION BY category
               ORDER BY COUNT(customer_id) DESC
           ) AS item_rank

    FROM customer_data
    GROUP BY category, item_purchased
)

SELECT item_rank,
       category,
       item_purchased,
       total_orders
FROM item_counts
WHERE item_rank <= 3;

#Q9. Are customer who repeat buyer (more than 5 previous purchases) also likely to subscribe?

select subscription_status,
count(customer_id) as repeat_buyers
from customer_data
where previous_purchases > 5
group by subscription_status;

#Q10. What is the revenue contribution of each age group?
select age_group,
sum(purchase_amount_usd) as total_revenue
 from customer_data
 group by age_group
 order by total_revenue asc;


