-- CHECKING COLUMNS AS MEASURES OR DIMNSIONS

select distinct category from dim_products;        -- DIMENSION
select distinct sales_amount from fact_sales;      -- MEASURE
select distinct product_name from dim_products;    -- DIMENSION
select distinct quantity from fact_sales;          -- MEASURE
select distinct birthdate from dim_customers;      -- DIMENSION
select distinct timestampdiff(year,birthdate,curdate()) as age from dim_customers;  -- MEASURE

 -- ID is Numeric but no sense in aggregating so its DIMESNION
 
 -- 1. DATABASE EXPLORATION
 
 -- a. Explore All objects in database
 select * from information_schema.tables;
 
 -- b. Explore All Columns in Database
 select * from information_schema.columns
 where table_name = "dim_customers";
 
 -- 2. DIMENSIONS EXPLORATION
 
 -- Identify unique values (or categories) in each dimension.
 -- Recognizing how data might be grouped or segmented , which is useful for later analysis.
    -- Ex DISTINCT (DIMENSION)
		-- DISTINCT (Country)
        -- DISTINCT (Category)
        -- DISTINCT (Product)
        
	-- a. Explore all the countries our customers come from
    select distinct country from dim_customers;
    
    -- b. Explore all Product Categories "The Major Divisions"
    select distinct category , subcategory , product_name from dim_products
    order by 1 , 2 , 3;
    
    -- 3. DATE EXPLORATION
    
    -- a . Identify the Earliest and Latest dates (Boundries)
         -- Understand the scope of data and the timespan
         -- Ex Min\Max [Date Dimension]
		 --    Min Order_date
         --    Max Create_date
         --    Min Birthdate
         
         -- Find the date of the first and last order  

select min(order_date) as first_order_date from fact_sales;
select max(order_date) as last_order_date from fact_sales;
select timestampdiff(year,min(order_date),max(order_date)) from fact_sales;
select order_date from fact_sales;

          -- Find the youngest and the oldest customer
		
select min(birthdates) as oldest_birthdate , 
timestampdiff(year,min(birthdates),curdate()) as oldest_age,
max(birthdates) as youngest_birth_date,
timestampdiff(year,max(birthdates),curdate()) as youngest_age
from dim_customers;

    -- 4. MEASURES EXPLORATION
       -- a . Calculate the key metric of business (Big Numbers)
	   -- b. Highest level of aggregation / Lowest level of Details
		  -- Ex SUM(sales) , AVG(price) , SUM(quantity)
          
-- FIND TOTAL SALES
select sum(sales_amount) as total_sales from fact_sales;

-- FIND HOW MANY ITEMS ARE SOLD
select sum(quantity) as total_quanity from fact_sales;

-- FIND THE AVERAGE SELLING PRICE 
select avg(price) as avg_price from fact_sales;

-- FIND THE TOTAL NUMBER OF ORDERS
select count(order_number) as total_orders from fact_sales;
select count(distinct(order_number)) as total_orders from fact_sales;

-- FIND TOTAL NUMBER OF PRODUCTS
select count(product_name) total_products from dim_products;
select count(distinct(product_name)) total_products from dim_products;
             
-- FIND TOTAL NUMBER OF CUSTOMERS 
select count(customer_key) as total_customers from dim_customers;

-- FIND THE TOTAL NUMBER OF CUSTOMERS THAT HAS PLACED AN ORDER
select count(distinct(customer_key)) as total_customers from fact_sales;


-- GENERATE REPORT THAT SHOWS ALL KEY METRICS OF THE BUSINESS
select 'Total sales' as measure_name , sum(sales_amount) as measure_value from fact_sales
union all
select 'Total_quantity' , sum(quantity)  from fact_sales
union all
select 'Average_price' , Avg(price) from fact_sales
union all
select 'Total Nr. orders' , count(distinct(order_number)) from fact_sales
union all
select 'Total Nr. Products' , count(product_name) from dim_products
union all
select 'Total Nr. Customers' , count(customer_key) from dim_customers;
    
  
		-- 5. MAGNITUDE ANALYSIS
             -- Compare the measure values by categories
             -- It helps us understand the importance of different categories
             -- Ex -- Aggregation [measure] by [Dimension]
                      -- Total sales by Country
                      -- Total Quantity by Country
                      -- Average sales by Product
                      -- Total orders by Customer
                      
-- FIND TOTAL CUSTOMERS BY COUNTRIES
select 
country , 
count(customer_key) as total_customers from dim_customers
group by country
order by total_customers desc;

-- FIND TOTAL CUSTOMERS BY GENDER
select 
gender , 
count(customer_key) as total_customers from dim_customers
group by gender
order by total_customers desc;

-- FIND TOTAL PRODUCTS BY CATEGORY
select
category , 
count(product_key) as total_products
from dim_products
group by category
order by total_products desc;

-- WHAT IS THE AVERAGE COST IN EACH CATEGORY
select 
category,
avg(cost) as Avg_costs
from dim_products
group by category
order by avg_costs desc;

-- WHAT IS THE TOTAL REVENUE GENERATED FOR EACH CATEGORY
select 
p.category ,
sum(f.sales_amount) as total_revenue
from fact_sales f
left join dim_products p 
on p.product_key = f.product_key
group by p.category
order by total_revenue desc;

-- WHAT IS THE TOTAL REVENUE GENERATED BY EACH CUSTOMER
select
c.customer_key,
c.first_name,
c.last_name,
sum(f.sales_amount) as total_revenue
from fact_sales f
left join dim_customers c 
on c.customer_key = f.customer_key
group by 
c.customer_key,
c.first_name,
c.last_name
order by total_revenue desc;

-- WHAT IS THE DISTRIBUTION OF ITEMS SOLD ACROSS COUNTRIES
select
c.country,
sum(f.quantity) as total_sold_items
from fact_sales f
left join dim_customers c
on c.customer_key = f.customer_key
group by 
c.country
order by total_sold_items desc;

 
          -- 6. RANKING ANALYSIS
             -- Order the values of dimensions by measure
             -- Top N performes | Bottom N performers
                -- Ex 
                     -- Rank[Dimension] by Agg[Measure]
                     -- Rank countries by Total Sales
                     -- Top 5 products by Quantity
                     -- Bottom 3 customers by Total Orders
                     
-- WHICH 5 PRODUCTS GENERATE THE HIGHEST REVENUE
select 
p.product_name,
sum(f.sales_amount) as Total_revenue
from fact_sales f
left join dim_products p
on p.product_key = f.product_key
group by p.product_name
order by total_revenue desc
limit 5;

-- WHAT ARE THE 5 WORST PERFORMING PRODUCTS IN TERMS OF SALES
select 
p.product_name,
sum(f.sales_amount) as Total_revenue
from fact_sales f
left join dim_products p
on p.product_key = f.product_key
group by p.product_name
order by total_revenue
limit 5;

-- WHICH 5 SUB-CATEGORY GENERATE THE HIGHEST REVENUE
select 
p.subcategory,
sum(f.sales_amount) as Total_revenue
from fact_sales f
left join dim_products p
on p.product_key = f.product_key
group by p.subcategory
order by total_revenue desc
limit 5;

-- WINDOW FUNCTIONS
select *
from (
select 
p.product_name,
sum(f.sales_amount) as total_revenue,
row_number() over (order by sum(f.sales_amount) desc) as rank_products
from fact_sales f
left join dim_products p
on p.product_key = f.product_key
group by p.product_name)t
where rank_products <=5;

-- FIND TOP-10 CUSTOMERS WHO HAVE GENERATED THE HIGHEST REVENUE  3 CUSTOMERS WITH THE FEWEST ORDERS PLACED
select 
c.customer_key,
c.first_name,
c.last_name,
sum(f.sales_amount) as total_revenue
from fact_sales f
left join dim_customers c
on c.customer_key = f.customer_key
group by
c.customer_key,
c.first_name,
c.last_name
order by total_revenue desc
limit 10;

-- FIND 3 CUSTOMERS WITH THE FEWEST ORDERS PLACED
select 
c.customer_key,
c.first_name,
c.last_name,
count(distinct(order_number)) as total_orders
from fact_sales f
left join dim_customers c
on c.customer_key = f.customer_key
group by
c.customer_key,
c.first_name,
c.last_name
order by total_orders 
limit 3;

-- CHECKING COLUMNS AS MEASURES OR DIMNSIONS

select distinct category from dim_products;        -- DIMENSION
select distinct sales_amount from fact_sales;      -- MEASURE
select distinct product_name from dim_products;    -- DIMENSION
select distinct quantity from fact_sales;          -- MEASURE
select distinct birthdate from dim_customers;      -- DIMENSION
select distinct timestampdiff(year,birthdate,curdate()) as age from dim_customers;  -- MEASURE

 -- ID is Numeric but no sense in aggregating so its DIMESNION
 
 -- 1. DATABASE EXPLORATION
 
 -- a. Explore All objects in database
 select * from information_schema.tables;
 
 -- b. Explore All Columns in Database
 select * from information_schema.columns
 where table_name = "dim_customers";
 
 -- 2. DIMENSIONS EXPLORATION
 
 -- Identify unique values (or categories) in each dimension.
 -- Recognizing how data might be grouped or segmented , which is useful for later analysis.
    -- Ex DISTINCT (DIMENSION)
		-- DISTINCT (Country)
        -- DISTINCT (Category)
        -- DISTINCT (Product)
        
	-- a. Explore all the countries our customers come from
    select distinct country from dim_customers;
    
    -- b. Explore all Product Categories "The Major Divisions"
    select distinct category , subcategory , product_name from dim_products
    order by 1 , 2 , 3;
    
    -- 3. DATE EXPLORATION
    
    -- a . Identify the Earliest and Latest dates (Boundries)
         -- Understand the scope of data and the timespan
         -- Ex Min\Max [Date Dimension]
		 --    Min Order_date
         --    Max Create_date
         --    Min Birthdate
         
         -- Find the date of the first and last order  

select min(order_date) as first_order_date from fact_sales;
select max(order_date) as last_order_date from fact_sales;
select timestampdiff(year,min(order_date),max(order_date)) from fact_sales;
select order_date from fact_sales;

          -- Find the youngest and the oldest customer
		
select min(birthdates) as oldest_birthdate , 
timestampdiff(year,min(birthdates),curdate()) as oldest_age,
max(birthdates) as youngest_birth_date,
timestampdiff(year,max(birthdates),curdate()) as youngest_age
from dim_customers;

    -- 4. MEASURES EXPLORATION
       -- a . Calculate the key metric of business (Big Numbers)
	   -- b. Highest level of aggregation / Lowest level of Details
		  -- Ex SUM(sales) , AVG(price) , SUM(quantity)
          
-- FIND TOTAL SALES
select sum(sales_amount) as total_sales from fact_sales;

-- FIND HOW MANY ITEMS ARE SOLD
select sum(quantity) as total_quanity from fact_sales;

-- FIND THE AVERAGE SELLING PRICE 
select avg(price) as avg_price from fact_sales;

-- FIND THE TOTAL NUMBER OF ORDERS
select count(order_number) as total_orders from fact_sales;
select count(distinct(order_number)) as total_orders from fact_sales;

-- FIND TOTAL NUMBER OF PRODUCTS
select count(product_name) total_products from dim_products;
select count(distinct(product_name)) total_products from dim_products;
             
-- FIND TOTAL NUMBER OF CUSTOMERS 
select count(customer_key) as total_customers from dim_customers;

-- FIND THE TOTAL NUMBER OF CUSTOMERS THAT HAS PLACED AN ORDER
select count(distinct(customer_key)) as total_customers from fact_sales;


-- GENERATE REPORT THAT SHOWS ALL KEY METRICS OF THE BUSINESS
select 'Total sales' as measure_name , sum(sales_amount) as measure_value from fact_sales
union all
select 'Total_quantity' , sum(quantity)  from fact_sales
union all
select 'Average_price' , Avg(price) from fact_sales
union all
select 'Total Nr. orders' , count(distinct(order_number)) from fact_sales
union all
select 'Total Nr. Products' , count(product_name) from dim_products
union all
select 'Total Nr. Customers' , count(customer_key) from dim_customers;
    
  
		-- 5. MAGNITUDE ANALYSIS
             -- Compare the measure values by categories
             -- It helps us understand the importance of different categories
             -- Ex -- Aggregation [measure] by [Dimension]
                      -- Total sales by Country
                      -- Total Quantity by Country
                      -- Average sales by Product
                      -- Total orders by Customer
                      
-- FIND TOTAL CUSTOMERS BY COUNTRIES
select 
country , 
count(customer_key) as total_customers from dim_customers
group by country
order by total_customers desc;

-- FIND TOTAL CUSTOMERS BY GENDER
select 
gender , 
count(customer_key) as total_customers from dim_customers
group by gender
order by total_customers desc;

-- FIND TOTAL PRODUCTS BY CATEGORY
select
category , 
count(product_key) as total_products
from dim_products
group by category
order by total_products desc;

-- WHAT IS THE AVERAGE COST IN EACH CATEGORY
select 
category,
avg(cost) as Avg_costs
from dim_products
group by category
order by avg_costs desc;

-- WHAT IS THE TOTAL REVENUE GENERATED FOR EACH CATEGORY
select 
p.category ,
sum(f.sales_amount) as total_revenue
from fact_sales f
left join dim_products p 
on p.product_key = f.product_key
group by p.category
order by total_revenue desc;

-- WHAT IS THE TOTAL REVENUE GENERATED BY EACH CUSTOMER
select
c.customer_key,
c.first_name,
c.last_name,
sum(f.sales_amount) as total_revenue
from fact_sales f
left join dim_customers c 
on c.customer_key = f.customer_key
group by 
c.customer_key,
c.first_name,
c.last_name
order by total_revenue desc;

-- WHAT IS THE DISTRIBUTION OF ITEMS SOLD ACROSS COUNTRIES
select
c.country,
sum(f.quantity) as total_sold_items
from fact_sales f
left join dim_customers c
on c.customer_key = f.customer_key
group by 
c.country
order by total_sold_items desc;

 
          -- 6. RANKING ANALYSIS
             -- Order the values of dimensions by measure
             -- Top N performes | Bottom N performers
                -- Ex 
                     -- Rank[Dimension] by Agg[Measure]
                     -- Rank countries by Total Sales
                     -- Top 5 products by Quantity
                     -- Bottom 3 customers by Total Orders
                     
-- WHICH 5 PRODUCTS GENERATE THE HIGHEST REVENUE
select 
p.product_name,
sum(f.sales_amount) as Total_revenue
from fact_sales f
left join dim_products p
on p.product_key = f.product_key
group by p.product_name
order by total_revenue desc
limit 5;

-- WHAT ARE THE 5 WORST PERFORMING PRODUCTS IN TERMS OF SALES
select 
p.product_name,
sum(f.sales_amount) as Total_revenue
from fact_sales f
left join dim_products p
on p.product_key = f.product_key
group by p.product_name
order by total_revenue
limit 5;

-- WHICH 5 SUB-CATEGORY GENERATE THE HIGHEST REVENUE
select 
p.subcategory,
sum(f.sales_amount) as Total_revenue
from fact_sales f
left join dim_products p
on p.product_key = f.product_key
group by p.subcategory
order by total_revenue desc
limit 5;

-- WINDOW FUNCTIONS
select *
from (
select 
p.product_name,
sum(f.sales_amount) as total_revenue,
row_number() over (order by sum(f.sales_amount) desc) as rank_products
from fact_sales f
left join dim_products p
on p.product_key = f.product_key
group by p.product_name)t
where rank_products <=5;

-- FIND TOP-10 CUSTOMERS WHO HAVE GENERATED THE HIGHEST REVENUE  3 CUSTOMERS WITH THE FEWEST ORDERS PLACED
select 
c.customer_key,
c.first_name,
c.last_name,
sum(f.sales_amount) as total_revenue
from fact_sales f
left join dim_customers c
on c.customer_key = f.customer_key
group by
c.customer_key,
c.first_name,
c.last_name
order by total_revenue desc
limit 10;

-- FIND 3 CUSTOMERS WITH THE FEWEST ORDERS PLACED
select 
c.customer_key,
c.first_name,
c.last_name,
count(distinct(order_number)) as total_orders
from fact_sales f
left join dim_customers c
on c.customer_key = f.customer_key
group by
c.customer_key,
c.first_name,
c.last_name
order by total_orders 
limit 3;

-- CHANGE OVERTIME TREND ANALYSIS
select
year(order_date) as order_year,
month(order_date) as order_month,
sum(sales_amount) as total_sales,
count(distinct customer_key) as total_customers,
sum(quantity) as total_quantity
from fact_sales
where order_date is not null
group by year(order_date), month(order_date)
order by order_year, order_month;

-- CUMULATIVE ANALYSIS [ RUNNING TOTAL & MOVING AVERAGE]
select order_year, total_sales,
sum(total_sales) over (order by order_year) as running_total_sales,
avg(avg_price) over (order by order_year) as moving_average_price
from (
  select year(order_date) as order_year,
  sum(sales_amount) as total_sales,
  avg(price) as avg_price
  from fact_sales
  group by year(order_date)
) t;

-- PERFORMANCE ANALYSIS [YEAR OVER YEAR vs AVERAGE]
with yearly_sales as (
  select p.product_name, year(f.order_date) as order_year, sum(f.sales_amount) as current_sales
  from fact_sales f left join dim_products p on p.product_key = f.product_key
  group by p.product_name, year(f.order_date)
)
select product_name, order_year, current_sales,
avg(current_sales) over (partition by product_name) as avg_sales,
current_sales - avg(current_sales) over (partition by product_name) as diff_from_avg,
lag(current_sales) over (partition by product_name order by order_year) as prev_year_sales,
current_sales - lag(current_sales) over (partition by product_name order by order_year) as yoy_change
from yearly_sales
order by product_name, order_year;

-- PART TO WHOLE [PROPOTIONAL ANALYSIS]
with category_sales as (
  select p.category, sum(f.sales_amount) as total_sales
  from fact_sales f left join dim_products p on p.product_key = f.product_key
  group by p.category
)
select category, total_sales,
sum(total_sales) over () as overall_sales,
round((total_sales / sum(total_sales) over ()) * 100, 2) as pct_of_total
from category_sales
order by total_sales desc;

-- DATA SEGMENTATION ANALYSIS 
-- PRODUCT COST SEGMENTATION
with product_segments as (
  select product_key, product_name, cost,
  case when cost < 100 then 'Below 100'
       when cost between 100 and 500 then '100-500'
       when cost between 500 and 1000 then '500-1000'
       else 'Above 1000' end as cost_range
  from dim_products
)
select cost_range, count(product_key) as total_products
from product_segments
group by cost_range
order by total_products desc;

-- CUSTOMER SEGMENTATION (VIP / Regular / New)
with customer_spending as (
  select c.customer_key, sum(f.sales_amount) as total_spending,
  min(f.order_date) as first_order, max(f.order_date) as last_order
  from fact_sales f left join dim_customers c on c.customer_key = f.customer_key
  group by c.customer_key
)
select customer_segment, count(customer_key) as total_customers from (
  select customer_key,
  case when timestampdiff(month, first_order, last_order) >= 12 and total_spending > 5000 then 'VIP'
       when timestampdiff(month, first_order, last_order) >= 12 and total_spending <= 5000 then 'Regular'
       else 'New' end as customer_segment
  from customer_spending
) t
group by customer_segment
order by total_customers desc;





