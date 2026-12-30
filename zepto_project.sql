create database zp;
use zp;

create table zepto_data (
Category VARCHAR(120),
name VARCHAR(150) NOT NULL,
mrp NUMERIC(8,2),
discountPercent NUMERIC(5,2),
availableQuantity INTEGER,
discountedSellingPrice NUMERIC (8,2), 
weightInGms INTEGER, 
outOfStock BOOLEAN,
quantity INTEGER
);

Alter table zepto_v3
rename to   zepto_data;

Alter table zepto_data
rename column ï»¿Category to Category;


-- data exploration

-- count of rows
SELECT count(*) FROM zepto_data;

-- Sample data
SELECT * FROM zepto_data
limit 10;

-- NULL values
SELECT * FROM zepto_data 
WHERE name IS NULL
OR 
Category IS NULL
OR
mrp IS NULL
OR
discountPercent IS NULL
OR
availableQuantity IS NULL
OR
discountedSellingPrice IS NULL
OR
weightInGms IS NULL
OR
outOfStock IS NULL
OR
quantity IS NULL;

-- different product category
SELECT distinct Category
FROM zepto_data 
order by Category;

-- Products in Stock Vs OutofStock
SELECT outOfStock , count(*)
FROM zepto_data
group by outofStock;

-- Product name present multiple times
select name, count(*) as "Number of SKU'S" 
FROM zepto_data
group by name 
having count(*) > 1
order by count(*) desc;

-- DATA CLEANING

-- Product with price = 0
select * from zepto_data
where mrp = 0 and discountedSellingPrice = 0;

SET SQL_SAFE_UPDATES = 0;

delete from zepto_data
where mrp = 0;

-- convert paise to rupees
update zepto_data
set mrp = mrp/100.0,
discountedSellingPrice = discountedSellingPrice/100.0;

select mrp, discountedSellingPrice from zepto_data;

-- Q1. Find the top 10 best-value products based on the discount percentage.
Select distinct name , mrp , discountpercent
from zepto_data
order by discountpercent desc
limit 10;

-- Q2.What are the Products with High MRP but Out of Stock
select distinct name , mrp 
from zepto_data 
where outOfStock = true and mrp > 300
order by mrp desc;

-- Q3.Calculate Estimated Revenue for each category
select category ,
sum(discountedSellingPrice * availableQuantity) AS Total_Revenue from zepto_data
group by category
order by Total_Revenue;

-- Q4. Find all products where MRP is greater than 500 and discount is less than 10%.
select distinct name , mrp , discountpercent 
from zepto_data 
where mrp > 500 and discountpercent < 10
order by mrp desc , discountpercent desc;

-- QS. Identify the top 5 categories offering the highest average discount percentage.
select category ,
round(AVG(discountPercent),2) as avg_discount 
from zepto_data 
group by category
order by avg_discount
limit 5;

-- Q6. Find the price per gram for products above 100g and sort by best value.
select distinct name , weightInGms , discountedSellingPrice ,
round( discountedSellingPrice/weightInGms , 2) AS Price_per_Gram
from zepto_data 
where weightInGms >= 100
order by  Price_per_Gram;

-- Q7. Group the products into categories like Low, Medium, Bulk.
select distinct name , weightInGms,
case when weightInGms < 1000 then 'low'
     when weightInGms < 5000 then 'Medium'
     else 'Bulk'
     end as Weight_Category
from zepto_data;

-- Q8. What is the Total Inventory Weight Per Category
select category , 
sum(weightInGms/availableQuantity) as Total_weight
from zepto_data
group by category
order by Total_weight;