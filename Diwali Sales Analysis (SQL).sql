use diwali;
-- displaying data
select * from diwali_sales;
-- sales summary
select sum(Amount) as total_revenue from diwali_sales;
select sum(Orders) as total_orders from diwali_sales;
select sum(Amount)/sum(Orders) as AOV from diwali_sales;
-- Find the total number of customers in each Age Group.
select `Age Group`,count(Cust_name) as count from diwali_sales
group by `Age Group`
order by count desc;
-- Calculate average purchase amount per Gender.
select Gender,avg(amount) as amt from diwali_sales
group by Gender;
-- Find the top 3 States by total sales (Amount).
select State,sum(Amount) as amt from diwali_sales
group by State
order by amt desc limit 3;
-- Count the number of married vs unmarried customers
select Marital_Status,count(Marital_Status) as cnt from diwali_sales
group by Marital_Status;
-- Find the average age of customers in each Zone.
select Zone,avg(Age) as avg_age from diwali_sales
group by Zone
order by avg_age;
-- Which Occupation has the highest total sales?
select Occupation,sum(amount) as amt from diwali_sales
group by Occupation
order by amt desc limit 1;
-- Find the total number of orders placed in each Product_Category.
select Product_Category,sum(orders) from diwali_sales as a
group by Product_Category
order by sum(orders) desc;
-- Identify the State-wise average order value.
select State,round(avg(Amount),2) as amt from diwali_sales
group by State 
order by amt desc;
-- Find customers whose total purchase amount is above the overall average amount.
with t as (select Cust_name,sum(Amount) as amt from diwali_sales
group by Cust_name)
select Cust_name,amt from t
where amt>=(select avg(amt) from t);
-- Get the Zone-wise contribution percentage to total sales.
select Zone,sum(Amount),round(sum(Amount)/(select sum(Amount) from diwali_sales),2)*100 from diwali_sales
group by Zone;
-- Find Product Categories where total orders > 100.
with product as (select Product_Category,sum(orders) as orders from diwali_sales
group by Product_Category)
select Product_Category,orders from product
where orders>100;
-- Find the minimum, maximum, and average Amount for each Occupation.
select Occupation,min(Amount),max(Amount),avg(Amount) from diwali_sales
group by Occupation;
-- Identify States where the average customer age > 30.
select State,avg(age) as avg_age from diwali_sales
group by State
having avg(age)>30
order by avg_age desc;
-- Count distinct products purchased by each customer.
select Cust_name, count(distinct(Product_ID)) as count from diwali_sales
group by Cust_name
order by count desc;
-- Find customers who spent more than the average spending of their Zone.
with cust as(select Cust_name,sum(Amount) as amt1,Zone from diwali_sales
group by Cust_name,Zone),
avgs as(select Zone,avg(amt1) as amt2 from cust
group by Zone)
select c.Cust_name,c.amt1,c.Zone from cust c
join avgs a
on c.Zone=a.Zone
where c.amt1>a.amt2;
-- Find Occupations whose total sales are greater than overall average sales per occupation.
with occ as (select Occupation,sum(Amount) as amt from diwali_sales
group by Occupation)
select Occupation,amt from occ
where amt>(select avg(amt) from occ);
-- Identify States that have more customers than the average number of customers per state.
with cte as(select State,count(distinct(Cust_name)) as dis_cust,count(Cust_name) as counts from diwali_sales
group by State)
select State,dis_cust from cte
where dis_cust>(select avg(counts) from cte);
-- Find customers who placed more orders than the average orders per customer.
with cust as( select Cust_name,sum(Orders) as total_orders from diwali_sales
group by Cust_name)
select Cust_name,total_orders from cust
where total_orders>(select avg(total_orders) from cust);
-- find the Age Group with the highest average order value.
select `Age Group`,avg(Orders) as orders from diwali_sales
group by `Age Group`
order by orders desc;
-- Rank customers within each State based on total purchase amount.
select Cust_name,State,sum(Amount) as amt,dense_rank() over (partition by State order by sum(Amount) desc) as cust_rank from diwali_sales
group by State,Cust_name
order by State;
-- Calculate running total of sales by Zone ordered by Amount.
SELECT
    Zone,
    Amount,
    SUM(Amount) OVER (
        PARTITION BY Zone
        ORDER BY Amount
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_total
FROM diwali_sales;
-- Find the top 3 customers per Zone
with ctc as (select Cust_name,Zone,sum(Amount) as amt, dense_rank() over (partition by Zone order by sum(Amount) desc) as ranked from diwali_sales
group by Zone,Cust_name)
select Cust_name,Zone,amt,ranked from ctc
where ranked in (1,2,3);
-- Calculate percentage contribution of each customer to their State’s total sales.
with cust_total as(select Cust_name,State,sum(Amount) as amt from diwali_sales
group by Cust_name,State
order by State),
state as(select State,sum(Amount) as total_amt from diwali_sales
group by State)
select c.Cust_name,c.State,c.amt/s.total_amt*100 as percentage_contribution from cust_total as c
join State as s
on c.State=s.State
where c.State=s.State;
-- Identify customers whose purchase amount is above the 75th percentile.
with per as(select Cust_name,sum(Amount) as amt, percent_rank() over (order by sum(Amount)) as percentage_rank from diwali_sales
group by Cust_name)
select Cust_name,amt,percentage_rank from per
where percentage_rank>0.75;
-- Find customers who contribute to the top 20% of total revenue (Pareto analysis).
with customers as (select Cust_name,sum(Amount) as Amount from diwali_sales
group by Cust_name),
running_total as(select Cust_name,Amount,sum(Amount) over (order by Amount desc) as running_customer_total,sum(Amount) over () as total_amt from customers)
select Cust_name,Amount,running_customer_total,(running_customer_total/total_amt)*100 from running_total
where running_customer_total<= total_amt*0.2;
-- Find Zones where female customers spend more than male customers.
with female as(select Zone,sum(Amount) as total_amt from diwali_sales
where Gender='F'
group by Zone),
male as(select Zone,sum(Amount) as total_amt_male from diwali_sales
where Gender='M'
group by Zone)
select f.Zone from female f
join male m 
on f.Zone=m.Zone
where f.total_amt>m.total_amt_male;
-- Compare married vs unmarried customers’ average order value.
with total_amt as(select Marital_Status,sum(Amount) as amt from diwali_sales
group by Marital_Status),
orders as(select Marital_Status,sum(Orders) as total_orders from diwali_sales
group by Marital_Status)
select a.Marital_Status,round((a.amt/o.total_orders),2) as AOV from total_amt a
join orders o
on a.Marital_Status=o.Marital_Status;
select Marital_Status,round(sum(Amount)/sum(Orders),2) as AOV from diwali_sales
group by Marital_Status;
-- Find States where a single Product_Category contributes more than 50% of total sales.
with product_category as (select State,Product_Category,sum(Amount) as amt from diwali_sales
group by State,Product_Category),
states as(select State,sum(Amount) as total_amt_per_state from diwali_sales
group by State)
select p.State,p.Product_Category,p.amt from product_category p
join states s
on p.State=s.State
where p.amt>=s.total_amt_per_state*0.5;
-- Identify customers who purchased from only one Product_Category.
select Cust_name,count(distinct(Product_Category)) as count_of_distinct from diwali_sales
group by Cust_name
having count_of_distinct=1;
-- Find cross-selling opportunities: customers who purchased from multiple product categories.
select Cust_name from ( select Cust_name,count(distinct(Product_Category)) as total_count from diwali_sales
group by Cust_name
having total_count>1) diwali_sales;
-- Detect repeat buyers (customers with more than 1 order).
select Cust_name,count(Orders) as repeat_customers from diwali_sales
group by Cust_name
having repeat_customers>1;
-- Find customers whose total spend is higher than the average spend of their Occupation.
with cust as(select Cust_name,Occupation,Sum(Amount) as total_amt from diwali_sales
group by Cust_name,Occupation),
occupation_avg as (select Occupation,avg(Amount) as avg_amt from diwali_sales
group by Occupation)
select a.Cust_name,a.total_amt,a.Occupation from cust a
join occupation_avg b
on a.Occupation=b.Occupation
where a.total_amt>b.avg_amt;
-- Identify top-performing Occupation per Zone based on sales.
with top_performing_Occupation_per_Zone as (select Zone,Occupation,sum(Amount) as amt,dense_rank() over (partition by Zone order by sum(Amount) desc) as top_performing_occupation  from diwali_sales
group by Zone,Occupation
order by Zone)
select Zone,Occupation,amt from top_performing_Occupation_per_Zone
where top_performing_occupation=1;
-- Identify Zones with the highest variance in purchase amount.
select Zone,round(var_samp(Amount),2) as var from diwali_sales
group by Zone
order by var desc limit 1;
-- “Which 3 States should marketing focus on for maximum revenue growth?”
select State,sum(Amount) as total_revenue from diwali_sales
group by State
order by total_revenue asc limit 3;
-- Which Age Group and Occupation combination generates the highest revenue?
select `Age Group`,Occupation,sum(Amount) as total_amt from diwali_sales
group by `Age Group`,Occupation
order by total_amt desc limit 5;
-- Which Product_Category has high order volume but low revenue?
with stats_category as (select Zone,sum(Orders) as total_order,sum(Amount) as total_amt from diwali_sales
group by Zone
order by total_order desc, total_amt asc)
select * from stats_category 
where total_order>(select avg(total_order) from stats_category) and
total_amt<(select avg(total_amt) from stats_category);
-- Create a customer segmentation using spending levels (Low / Medium / High).
with segmentation as (select Cust_name,sum(Amount) as total_amt from diwali_sales group by Cust_name)
select Cust_name,total_amt,
case 
when ntile(3) over (order by total_amt desc)=1 then 'High'
when ntile(3) over (order by total_amt desc)=2 then 'Medium'
else 'Low'
end as customer_segmentation
from segmentation;
-- Find outliers in purchase Amount.
select Amount from diwali_sales
where Amount<(select round(avg(Amount)-(3*stddev(Amount)),2) from diwali_sales) and 
Amount>(select round(avg(Amount)+(3*stddev(Amount)),2) from diwali_sales);



















