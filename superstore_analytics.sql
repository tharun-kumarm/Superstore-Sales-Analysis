-- SUPERSTORE SALES ANALYTICS PROJECT
-- DATABASE : SUPERSTORE_PROJECT
-- TABLE    : SUPERSTORE


-- use the data base
use superstore_project;

-- to show the tables
show tables;

-- create table
CREATE TABLE superstore (
    `Row ID` INT,
    `Order ID` VARCHAR(30),
    `Order Date` VARCHAR(20),
    `Ship Date` VARCHAR(20),
    `Ship Mode` VARCHAR(30),
    `Customer ID` VARCHAR(30),
    `Customer Name` VARCHAR(100),
    `Segment` VARCHAR(30),
    `Country/Region` VARCHAR(50),
    `City` VARCHAR(100),
    `State/Province` VARCHAR(100),
    `Postal Code` VARCHAR(20),
    `Region` VARCHAR(30),
    `Product ID` VARCHAR(30),
    `Category` VARCHAR(50),
    `Sub-Category` VARCHAR(50),
    `Product Name` VARCHAR(255),
    `Sales` DECIMAL(12,4),
    `Quantity` INT,
    `Discount` DECIMAL(5,2),
    `Profit` DECIMAL(12,4)
);

--  for import the file by manually

load Data  local infile "D:/data_analyst/own project/Mysql/Superstore.csv"
into table superstore
fields terminated by ','
enclosed by '"'
lines terminated by '\n'
ignore 1 rows ;

-- check the server setting
show global variables like  "local_infile";

-- to on the server setting
set global local_infile=1;

-- check total rows
select count(*) as total_rows
from superstore;

-- check datas
select * from superstore limit 20;

-- check column structure
describe superstore;


-- DATA CLEANING & VALIDATION


-- to check null values,missing,remove spaces,
select 
sum(`row id` is null or trim(`row id`) = '') as missing_row_id,
sum(`order ID` is null or trim(`order ID`) = '' ) as missing_orderID,
sum(`order date` is null or trim(`order date`) = '')as missing_order_date,
sum(`ship date` is null or trim(`ship date`) = '') as missing_ship_date,
sum(`ship mode` is null or trim(`ship mode`)= '') as missing_ship_mode,
sum(`customer ID` is null or trim(`customer ID`)='') as missing_customer_id,
sum(`Customer Name` is null or trim(`Customer Name`)='') as missing_customer_name,
sum(`Segment` is null or trim(`Segment`)='') as missing_Segment,
sum(`Country/Region` is null or trim(`Country/Region`)='') as missing_Country_Region,
sum(`City` is null or trim(`City`)='') as missing_City,
sum(`State/Province` is null or trim(`State/Province`)='') as missing_State_Province,
sum(`Postal Code` is null or trim(`Postal Code`)='') as missing_Postal_Code,
sum(`Region` is null or trim(`Region`)='') as missing_Region,
sum(`Product ID` is null or trim(`Product ID`)='') as missing_Product_ID,
sum(`Category` is null or trim(`Category`)='') as missing_Category,
sum(`Sub-Category` is null or trim(`Sub-Category`)='') as missing_sub_Category,
sum(`Product Name` is null or trim(`Product Name`)='') as missing_Product_Name,
sum(`Sales` is null ) as missing_Sales,
sum(`Quantity` is null ) as missing_quantity,
sum(`Discount` is null ) as missing_Discount,
sum(`Profit` is null ) as missing_Profit
from superstore;

-- to check the duplicated row id values
SELECT `Row ID`, COUNT(*) AS count
FROM superstore
GROUP BY `Row ID`
HAVING COUNT(*) > 1;

-- to check duplicate order id
select `order id`,count(*) as row_count
from superstore
group by `order id`
having count(*) > 1
limit 10;

-- to check the date format
select
case
when `Order Date` like '%-%' then 'Hyphen'
when `Order Date` like '%/%' then 'slash'
else 'other'
end as date_format,
count(*) as count_date
from superstore
group by date_format;

select distinct `order date` from 
superstore limit 50;

-- converting order date format

select 
`order date`,
case
when `order date` like '%-%'
then str_to_date(`order date`,'%d-%m-%Y')
when `order date` like '%/%'
then str_to_date(`order date`,'%m/%d/%Y')
end as converted_date
from superstore
limit 20;

-- to check all date are converted

select
count(*) as invalid_order_date
from superstore
where
(`order date` like '%-%'
and str_to_date(`order date`,'%d-%m-%Y') is null)
or
('order date' like '%/%'
and str_to_date('order date','%m/%d/%Y') is null); 

select distinct `ship date` from
superstore limit 20;

-- to check the ship date format
select
case
when `ship date` like '%-%' then 'hyphen'
when `ship date` like '%/%' then 'slash'
else 'other'
end as date_format,
count(*) as count_date
from superstore
group by date_format;

-- to conert the ship date format in sql format
select
`ship date`,
case
when `ship date` like '%-%'
then str_to_date(`ship date`,'%d-%m-%Y')
when `ship date` like '%/%'
then str_to_date(`ship date`,'%m/%d/%Y')
end as converted_ship_date
from superstore
limit 20;

-- to check the ship date format
select
count(*) as invalid_Ship_date
from superstore
where
(`ship date` like '%-%'
and str_to_date(`ship date`,'%d-%m-%Y') is null)
or
(`ship date` like '%/%'
and str_to_date(`ship date`,'%m/%d/%Y') is null);


-- negative sales

select count(*) as Negative_sales
from superstore
where sales<0;

-- negative profit
select count(*) as negative_profit
from superstore
where profit<0;

-- quantity validation
select count(*) as invalid_quanitity
from superstore
where quantity <0;

-- disccount validation
select count(*) as invalid_discount
from superstore
where discount < 0 or discount > 1;

-- create backup table

create table superstore_backup as
select * from superstore;

-- to add columns
alter table superstore
add column order_date_new date,
add column ship_date_new date;

-- update table column with new columns

update superstore
set
order_date_new=case
when `order date` like '%-%'
then str_to_date(`order date`,'%d-%m-%Y')
when `order date` like '%/%'
then str_to_date(`order date`,'%m/%d/%Y')
end,
ship_date_new=case
when `ship date` like '%-%'
then str_to_date(`ship date`,'%d-%m-%Y')
when `ship date` like '%/%'
then str_to_date(`ship date`,'%m/%d/%Y')
end;

describe superstore;

-- to check the conversion

select
`order date`,order_date_new,
`ship date`,ship_date_new
from superstore
limit 10;

-- drop old column and rename new column
alter table superstore
drop column `order date`,
drop column `ship date`;

alter table superstore
change order_date_new `Order Date` date,
change ship_date_new `Ship Date` date;


-- OVERALL BUSINESS PERFORMANCE

select * from superstore;

-- important business kpis

-- total sales
select sum(sales) as total_sales from superstore;

-- total  profit
select sum(profit) as total_profit from superstore;

-- total quantity
select sum(quantity) as total_quantity from superstore;

-- total orders
select count(distinct `order id`) as total_orders from superstore;

-- total customers
select count(distinct `customer id`) as total_customers from superstore;

-- total products
select count(distinct `product name`) as total_products from superstore;

-- SALES PERFORMANCE

select 
sum(sales)/
count(distinct `Order ID`) as average_order_value from superstore;

-- average sales per customer
select
sum(sales)/
count(distinct `customer ID`) as average_salesper_customer from superstore;

-- profit margin
select
(sum(profit)/sum(sales))*100 as ptofitt_margin_percentage from superstore;

-- SALES PERFORMANCE

-- sales by category
select
category,
sum(sales) as total_sales
from superstore
group by category
order by total_sales desc;


-- sales by sub-category

select
`sub-category`,
sum(sales) as total_sales
from superstore
group by `sub-category`
order by total_sales desc;

-- Top 10 products by sales
select
`Product ID`,
`product name`,
sum(sales) as total_sales
from superstore
group by
`Product ID`,`product name`
order by total_sales DESC limit 10;


-- sales over time - year
select
year(`order date`) as year,
sum(sales) as total_sales
from superstore
group by year(`order date`)
order by year;

-- sales over time - month
select
year (`order date`) as year,
month(`order date`) as month_number,
monthname(`order date`) as month,
sum(sales) as total_sales
from superstore
group by 
year(`order date`),
month(`order date`),
monthname(`order date`)
order by year,month_number;

-- sales by region
select 
region,
sum(sales) as total_sales
from superstore
group by region
order by total_sales desc;

-- sales by state
select
`State/Province`,
sum(sales) as total_sales
from superstore
group  by `State/Province`
order  by total_sales desc;

-- top 10 city by sales
select 
city,
sum(sales) as total_sales
from superstore
group by city
order by total_sales desc
limit 10;

-- PROFITABILITY ANALYSIS

-- profit by category & sub category

select
category,
sum(sales) as total_sales,
sum(profit) as total_profit,
(sum(profit)/sum(sales))*100 as profit_margin
from superstore
group by category
order by total_profit desc;

select
`sub-category`,
sum(sales) as total_sales,
sum(profit) as total_profit,
(sum(profit)/sum(sales))*100 as profit_margin
from superstore
group by `sub-category`
order by total_profit desc;

-- top 10 prducts by profit

select
`product ID`,`Product name`,
sum(sales) as total_sales,
sum(profit) as total_profit
from superstore
group by `product ID`,`Product name`
order by total_profit desc
limit 10;

-- loss making products
select
`product ID`,`product name`,
sum(sales) as total_sales,
sum(profit) as total_profit
from superstore
group by `product ID`,`product name`
having  sum(profit) < 0
order by total_profit asc;

-- high sales+low or negative profit products

select
`product ID`,`product name`,
sum(sales) as total_sales,
sum(profit) as total_profit,
(sum(profit)/sum(sales))*100 as profit_margin
from superstore
group by `product ID`,`product name`
having sum(sales) > 1000 and sum(profit) <= 0
order by total_sales desc;

-- loss making regions
select
region,
sum(sales) as total_sales,
sum(profit) as total_profit,
(sum(profit)/sum(sales))*100 as profit_margin
from superstore
group by region
order by total_profit asc;

select
`State/Province`,
sum(sales) as total_sales,
sum(profit) as total_profit,
(sum(profit)/sum(sales))*100 as profit_margin
from superstore
group by `State/Province`
having sum(profit) < 0
order by total_profit;

--  CUSTOMER ANALYSIS
-- customers segment with highest sales

select
segment,
sum(sales) as total_sales
from superstore
group by segment
order by total_sales desc;

-- customer segments generate highest profit
select
segment,
sum(profit) as total_profit
from superstore
group by segment
order by total_profit desc;

-- top 10 customer by sales
select
`Customer ID`,`Customer Name`,
sum(sales) as total_sales 
from superstore 
group by `Customer ID`,`Customer Name`
order by total_sales desc
limit 10;

-- most profitable customers
select
`Customer ID`,`Customer Name`,
sum(profit) as total_profit
from superstore
group by `Customer ID`,`Customer Name`
order by total_profit desc
limit 10;

-- customers with high sales with low profit
select 
`Customer ID`,`Customer Name`,
sum(sales) as total_sales,
sum(profit) as total_proft,
(sum(profit)/sum(sales))*100 as profit_margin
from superstore
group by `Customer ID`,`Customer Name`
having sum(sales) > 5000 and sum(profit) <= 0 
order by total_sales desc;

-- GEOGRAPHIC ANALYSIS
 
-- regions with sales 

select
region,
sum(sales) as total_sales
from superstore
group by region
order by total_sales desc;

-- region with profit
select
region,
sum(profit) as total_profit
from superstore
group by region
order by total_profit desc;

-- states with poor profit
select
`State/Province`,
sum(sales) as total_sales,
sum(profit) as total_profit,
(sum(profit)/sum(sales))*100 as profit_margin
from superstore
group by `State/Province`
having sum(profit) < 0
order by total_profit;

-- city with highest sales
select 
city,
sum(sales) as total_sales
from superstore
group by city
order by total_sales desc
limit 10;

-- city with highest profit
select
city,
sum(sales) as total_sales,
sum(profit) as total_profit
from superstore
group by city
order by total_profit desc
limit 10;

-- top 10 loss cities
select
city,
sum(sales) as total_sales,
sum(profit) as total_profit
from superstore
group by city
having sum(profit) < 0
order by total_profit asc
limit 10;

-- TIME ANALYSIS
-- Time based analaysis

-- sales changing by year

select
year(`order date`) as year,
sum(sales) as total_sales,
sum(profit) as total_profit
from superstore
group by year(`order date`)
order by year;

-- sales by month
select
month(`order date`) as month_number,
monthname(`order date`) as month,
sum(sales) as total_sales,
sum(profit) as total_profit
from superstore
group by 
month(`order date`),
monthname(`order date`)
order by month_number;


-- highest sales month
select
monthname(`order date`) as month,
sum(sales) as total_sales
from superstore
group by month(`order date`),monthname(`order date`)
order by total_sales desc
limit 1;

-- lowest sales month
select
monthname(`order date`) as month,
sum(sales) as total_sales
from superstore
group by month(`order date`),monthname(`order date`)
order by total_sales asc
limit 1;

-- highest profit month
select
monthname(`order date`) as month,
sum(profit) as total_profit
from superstore
group by month(`order date`),monthname(`order date`)
order by total_profit desc 
limit 1;

-- lowest profit month
select
monthname(`order date`) as month,
sum(profit) as total_profit 
from superstore
group by month(`order date`), monthname(`order date`)
order by total_profit asc
limit 1;

-- sales or profit trends over time 
select
year(`order date`) as year,
month(`order date`) as month_number,
monthname(`order date`) as month,
sum(sales) as total_sales,
sum(profit) as total_profit
from superstore
group by
year(`order date`),
month(`order date`),
monthname(`order date`)
order by year,month_number;
	
--  DISCOUNT ANALYSIS
select
avg(discount) as avg_discount,
min(discount) as min_discount,
max(discount) as max_discount
from superstore;

select
discount,
count(*) as total_rows,
sum(sales) as total_sales,
sum(profit) as total_profit
from superstore
group by discount
order by discount;

-- categories with highest discount

select
category,
avg(discount) as avg_discount,
sum(sales) as total_sales,
sum(profit) as total_profit
from superstore
group by category
order by avg_discount desc;

-- does providing higher discount increases sales

select
discount,
sum(sales) as total_sales,
avg(sales) as avg_sales
from superstore
group by discount
order by discount;

select
case
when discount = 0 then 'No discount'
when discount <=0.20 then 'Min discount'
when discount <=0.40 then 'Medium discount'
else 'High discount'
end as discount_level,
sum(sales) as total_sales,
avg(sales) as avg_sales
from superstore
group by discount_level
order by total_sales desc;


-- Does higher discount reduce profitability?
select
discount,
sum(sales) as total_sales,
sum(profit) as total_profit,
(sum(profit)/sum(sales))*100 as profit_margin
from superstore
group by discount
order by discount;


-- Which products have high discounts but low or negative profit?
select
`product ID`,`product Name`,
avg(discount) as avg_discount,
sum(sales) as total_sales,
sum(profit) as total_profit
from superstore
group by
`product ID`,`product Name`
having avg(discount) > 0.40 and sum(profit) < 0
order by avg_discount desc, total_profit asc;

-- SHIPPING ANALYSIS

--  Which shipping modes are most commonly used?
select
`ship mode`,
count(*) as total_shipments,
count(distinct `order ID`) as total_orders
from superstore
group by `ship mode`
order by total_orders desc;


-- average delivery time
select
avg(datediff(`ship date`,`order date`)) as avg_delivery_days
from superstore;

select
`ship mode`,
avg(datediff(`ship date`,`order date`)) as avg_delivery_days
from superstore
group by `ship mode`
order by avg_delivery_days;

-- Which shipping mode has the best performance?
select
`ship mode`,
count(distinct `order ID`) as total_orders,
avg(datediff(`ship date`,`order date`)) as avg_delivery_days,
sum(sales) as total_sales,
sum(profit) as total_profit,
(sum(profit)/sum(sales))*100 as profit_margin
from superstore
group by `ship mode`
order by avg_delivery_days;

-- Does shipping mode have any relationship with profitability?
select
`ship mode`,
sum(sales) as total_sales,
sum(profit) as total_profit,
avg(profit) as avg_profit,
(sum(profit)/sum(sales))*100 as profit_margin
from superstore
group by `ship mode`
order by profit_margin desc;
select * from superstore;
describe superstore;
