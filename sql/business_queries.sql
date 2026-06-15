SELECT * FROM Customer_Behaviour_Analysis;

-- Business Insights Questions
------------------------------------------------------------------------------------------------------------------

-- 1. Which Category generates highest revenue ?

    SELECT 
    category,
    ROUND(SUM(purchase_amount::numeric), 2) AS highest_revenue
    FROM Customer_Behaviour_Analysis
    GROUP BY category
    ORDER BY highest_revenue DESC;

-- Business Problem :- Company does not know which category contributes most to revenue.
--  Impact :- 
               -- Helps priortize high-performing categories
			   -- Optimizes inventory planning
			   -- improves marketing ROI

 -- ---------------------------------------------------------------------------------------------------------------

 -- 2. Are discount acutally increasing purchase value ?

	SELECT 
    discount_applied,
    ROUND(SUM(purchase_amount::numeric), 2) AS total_revenue
    FROM Customer_Behaviour_Analysis
    GROUP BY discount_applied

  -- Business Problem:- Discounts may reduce profit without increasing sales. 
  -- Impact:-   
                 -- Identify effectiveness of discounts
				 -- Reduce unnecessary discount costs
				 -- Improve Profit Margins

--------------------------------------------------------------------------------------------------------------   

 -- 3. What is the Total revenue by male and female customer ?

	SELECT 
    gender,
    ROUND(SUM(purchase_amount::numeric), 2) AS highest_revenue
    FROM Customer_Behaviour_Analysis
    GROUP BY gender
    ORDER BY highest_revenue DESC

  --  Business Problem:- Lack of understanding of revenue contribution by gender segments.

     -- Impact:- 
	            -- Help design targeted marketing campaign
				-- Improves customer segmentation strategy
				-- Enhances personalization efforts


-----------------------------------------------------------------------------------------------------------------


-- 4. which customer used a discount but still spent more then the average purchase amount?

   
	SELECT 
	    customer_id,
		purchase_amount,
		discount_applied
	FROM Customer_Behaviour_Analysis
	WHERE discount_applied = 'Yes' AND purchase_amount >(SELECT AVG(purchase_amount) From Customer_Behaviour_Analysis)
	ORDER BY purchase_amount DESC
	LIMIT 10;

	-- Business Problem:- Company cannot identify high-spending customers who are also discount users.

	   -- Impact:-
	            -- Identifies premium-sensitive customers
				-- enables targeted discount campaigns
				-- Improves customers retention and revenue


-----------------------------------------------------------------------------------------------------------------

-- 5. which are the top/bottom 5 products with the highest average review rating.

      SELECT
	        item_purchased,
			ROUND(AVG(review_rating::numeric), 2) AS Avg_ratings
	  FROM Customer_Behaviour_Analysis
	  GROUP BY item_purchased
	  ORDER BY Avg_ratings DESC
	  LIMIT 5;

	   SELECT
	        item_purchased,
			ROUND(AVG(review_rating::numeric), 2) AS Avg_ratings
	  FROM Customer_Behaviour_Analysis
	  GROUP BY item_purchased
	  ORDER BY Avg_ratings ASC
	  LIMIT 5;

  	  -- Business Problem:- No visibility into product performance based on customer satisfaction.
      -- Impact:-
	            -- Promotes high-performing products
				-- Improves low-rated products
				-- enhances customer experience


-------------------------------------------------------------------------------------------------------------------------				

-- 6. Average purchase: Standard vs Express shipping

      SELECT
        shipping_type,
        COUNT(DISTINCT customer_id) AS order_placed,
        ROUND(AVG(purchase_amount::numeric), 2) AS avg_purchase,
        ROUND(SUM(purchase_amount::numeric), 2) AS revenue
      FROM Customer_Behaviour_Analysis
      WHERE shipping_type IN ('Standard', 'Express')
      GROUP BY shipping_type
      ORDER BY revenue DESC;


  -- Business Problem:- Unclear if faster shipping leads to higher spending
  --  Impact:-
            -- Helps optimizes shipping pricing startegy
			-- Encourage premium shipping adoption
			-- INcrease average order value

------------------------------------------------------------------------------------------------------------

-- 7. Do subscribed customers spend more ? Compare average speed and total revenue b/w subscribesrs and non subscribers?

   SELECT
     subscription_status,
	 COUNT(customer_id) AS users,
	 ROUND(AVG(purchase_amount:: numeric), 2) AS avg_revenue,
	 ROUND(SUM(purchase_amount:: numeric), 2) AS total_revenue
	 
	FROM
	    Customer_Behaviour_Analysis
	GROUP BY subscription_status

--  Business Problem:- The effectiveness of subscription program is unknown.
   -- Impact:- 
            -- Validate subscription model performance
			-- Improves customer loyalty progress
			-- Increases customer lifetime value

--------------------------------------------------------------------------------------------------------------

-- 8. Top % product with highest discount usage %

    SELECT
	     item_purchased,
		 COUNT(item_purchased) AS total_number_of_time_sold,
		 COUNT(CASE WHEN discount_applied= 'Yes' Then 1 END) AS Number_of_times_sold_when_discount_applied,
		 COUNT(CASE WHEN discount_applied= 'Yes' Then 1 END) * 100.0 / COUNT(*) AS discount_percent
	FROM Customer_Behaviour_Analysis
	GROUP BY item_purchased
	ORDER BY discount_percent DESC
	LIMIT 5;

--  Business Problem:- Some products may be overly dependet on discounts.
    -- Impact:-
	         -- Identifies discount-driven products
			 -- Helps optimize pricing strategy
			 -- Reduces profit margin loss

------------------------------------------------------------------------------------------------

-- 9. Segment customer into new, returning and loyal based on their total no. of previous purchases, and show the count of each segment.

    SELECT 
    CASE
        WHEN previous_purchases = 0 THEN 'New Customer'
        WHEN previous_purchases BETWEEN 1 AND 15 THEN 'Returning Customer'
        ELSE 'Loyal Customers'
    END AS customer_segment,
    COUNT(*) AS customer_count
    FROM Customer_Behaviour_Analysis
    GROUP BY CASE
        WHEN previous_purchases = 0 THEN 'New Customer'
        WHEN previous_purchases BETWEEN 1 AND 15 THEN 'Returning Customer'
        ELSE 'Loyal Customers'
    END;

--- Business Problem :- Lack of customer segmentation to generic strategies.
            -- Impact:- 
			         -- Enables personalized marketing
					 -- Improves retentionstrategies
					 -- Increases conversion rates


----------------------------------------------------------------------------------------------------

-- 10. Are Customers who are repeat buyers (more than 5 previous purchase) also likely to subscribe

   WITH base_data AS (
    SELECT
        CASE
            WHEN previous_purchases > 5 THEN 'Repeat Buyers'
            ELSE 'Normal Buyers'
        END AS customer_type,
        subscription_status
    FROM Customer_Behaviour_Analysis
),
agg_data AS (
    SELECT
        customer_type,
        subscription_status,
        COUNT(*) AS customer_count
    FROM base_data
    GROUP BY customer_type, subscription_status
)

SELECT
    customer_type,
    subscription_status,
    customer_count,
    ROUND(
        customer_count * 100.0 /
        SUM(customer_count) OVER (PARTITION BY customer_type),
        2
    ) AS percents
FROM agg_data;


--  Business Problem:-  Unclear relationship between loyality and subscription.
          -- Impact:-
		          -- Improves subscription targeting
				  -- Increases conversion to Paid progress
				  -- Increase customer retention strategy

----------------------------------------------------------------------------------------

-- 11. What are top 3 most purchased product within each category ?

    WITH item_counts AS (
    SELECT
        category,
        item_purchased,
        COUNT(*) AS total_purchased
    FROM Customer_Behaviour_Analysis
    GROUP BY category, item_purchased
),
ranked_items AS (
    SELECT
        category,
        item_purchased,
        total_purchased,
        RANK() OVER (
            PARTITION BY category
            ORDER BY total_purchased DESC
        ) AS rnk
    FROM item_counts
)

SELECT
    category,
    item_purchased,
    total_purchased,
    rnk
FROM ranked_items
WHERE rnk <= 3;

---- Business Problem:- The Company doesnt't known top-performing product within category.
        -- Impact:- 
		          -- Improves product placement & recommendations
				  -- Helps inventory optimization
				  -- Increase sales through best-sellers

-----------------------------------------------------------------------------------------------------------------

-- 12. what is the revenue contribution of each age group ?

   SELECT
        CASE 
		    WHEN age BETWEEN 18 AND 25 THEN '18-25'
			WHEN age BETWEEN 26 AND 35 THEN '26-35'
			WHEN age BETWEEN 36 AND 50 THEN '26-50'
			ELSE '51+'
		END AS age_group,
		ROUND(SUM(purchase_amount:: numeric), 2) AS total_revenue
	FROM Customer_Behaviour_Analysis
	GROUP BY CASE 
		    WHEN age BETWEEN 18 AND 25 THEN '18-25'
			WHEN age BETWEEN 26 AND 35 THEN '26-35'
			WHEN age BETWEEN 36 AND 50 THEN '26-50'
			ELSE '51+'
		END
		ORDER BY total_revenue DESC

---- Business Problem:- No visibility into which age group contributes to revenue.
        -- Impect:-
		         -- Enables age based targeting
				 -- enhances marketing efficiency