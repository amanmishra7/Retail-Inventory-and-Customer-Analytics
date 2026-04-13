use retail;

select * from product_dim;
select * from calendar_dim;
select * from customer_dim;
select * from inventory_dim;
select * from sales_dim;
select * from store_dim;

-- Data Cleaning and standardizing

select ProductID , ProductName , upper(Trim(category)) as CleanCategory,
Brand,CostPrice,SellingPrice from product_dim;

select saleID , ProductID , CustomerID , StoreID , cast(date as DATE) as SalesDate,
Quantity , Discount from sales_fact;

select CustomerID , Name , Gender , City , State , Age , cast(JoinDate as DATE) as Joindate , 
LoyaltyTier from customer_dim ;

-- nulls , missing values & data correction

select InventoryID , Date , ProductID , StoreID , OpeningStock , PurchaseQty , SalesQty ,
coalesce(ClosingStock, 0) as ClosingStock from inventory_fact;

select CustomerID , Name , Gender , City , State , Age , cast(JoinDate as DATE) as Joindate , 
coalesce(LoyaltyTier, 'Silver') as LoayltyTier from customer_dim ;

-- Joining datasets

select s.SaleID , s.Date , s.Quantity , p.ProductName , p.Category , c.Name , st.Region , st.StoreName	
from sales_fact s 
join product_dim p on s.productid = p.productid 
join customer_dim c on s.customerid = c.customerid
join store_dim st on s.storeid = st.storeid; 

-- date problems

select 
date,year(date) as Year,
month(date) as Month,
day(date) as Day,
monthname(date) as MonthName,
quarter(date) as Quarter,
week(date) as Weekofyear,
format(date, 'MM-YYYY') as YearMonth 
from Calendar_dim;

-- Daily sum

select s.date, p.productid, p.productname, s.storeid, sum(s.quantity) as TotalQty
from sales_fact s
join product_dim p on s.productid = p.productid
group by s.date, p.productid , s.storeid , p.productname
order by TotalQty desc;

select year(date) as Year ,
month(date) as month,
productid, storeid , sum(Quantity) as TotalQty
from sales_fact
group by year , month, productid, storeid;

-- Business data

select p.productid , p.productname, round(sum(p.sellingPrice) / sum(s.quantity),0) as ASP 
from sales_fact s
join product_dim p on s.productid = p.productid
group by p.productid , p.productname
order by ASP desc;

select category , sum(sellingprice)as CategorySales,
(sum(sellingprice)*100/(select sum(Totalamount) from sales_fact)) as contribution_pct
from sales_fact s
join product_dim p on s.productid = p.productid
group by category; 


-- SCD (Slowly changing dimension)

select p.productid , p.productname ,s.date , coalesce(p.sellingprice , s.discount) as EffectivePrice
from sales_fact s
join product_dim p
on s.productid = p.productid ; 

select s.productid
from sales_fact s
left join product_dim p
on s.productid = p.productid
where p.productid is null;


create table fact_sales as
select s.Saleid , s.date as SalesDate , s.ProductID,
p.Category , p.Brand ,st.StoreID, st.region as StoreRegion,
s.CustomerID , s.Quantity , p.SellingPrice as TotalAmount 
from sales_fact s
join product_dim p on s.productid = p.productid 
join customer_dim c on s.customerid = c.customerid 
join store_dim st on s.storeid = st.storeid ;

Select * from fact_sales