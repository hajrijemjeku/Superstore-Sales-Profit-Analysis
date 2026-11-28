use Superstore;

select * from stg_superstore;


-- 1.Create and Populate dim_customers
create table dim_customers (
	customer_id varchar(20) primary key,
	customer_name varchar(100),
	segment varchar(50)
);

insert into dim_customers (customer_id, customer_name, segment)
select distinct customer_id, customer_name, segment from stg_superstore;


-- 2.Create and Populate dim_products
-- Superstore has a few Product IDs with 2 slightly different names.
create table dim_products (
    product_id varchar(30) primary key,
    product_name varchar(255),
    category varchar(50),
    sub_category varchar(50)
);

insert into dim_products (product_id, product_name, category, sub_category)
select product_id, 
       max(product_name) as product_name,
       max(category) as category,
       max(sub_category) as sub_category
from stg_superstore
group by product_id;


-- 3.Create and populate dim_locations
-- Superstore has no location_id so we generate one by using IDENTITY
create table dim_locations(
    location_key int identity(1,1) primary key,
    country varchar(50),
    region varchar(50),
    state varchar(50),
    city varchar(50),
    postal_code varchar(20)
)

insert into dim_locations (country, region, state, city, postal_code) 
select distinct country, region, state, city, isnull(postal_code, '00000') from stg_superstore;


-- 4.Create and populate fact_orders
create table fact_orders (
    row_id int primary key,
    order_id varchar(30),
    order_date date,
    ship_date date,
    ship_mode varchar(50),
    customer_id varchar(20) foreign key references dim_customers(customer_id),
    product_id varchar(30) foreign key references dim_products(product_id),
    location_key int foreign key references dim_locations(location_key),
    sales decimal(18,4),
    quantity int,
    discount decimal(18,4),
    profit decimal(18,4)
)

insert into fact_orders (row_id, order_id, order_date, ship_date, ship_mode, customer_id, product_id, location_key,
                         sales, quantity, discount, profit)
select s.row_id, s.order_id, s.order_date, s.ship_date, s.ship_mode, s.customer_id, s.product_id, l.location_key, s.sales, s.quantity, s.discount, s.profit
       from stg_superstore s
       left join dim_locations l
       on s.country = l.country
       and s.region = l.region
       and s.state = l.state
       and s.city = l.city
       and isnull(s.postal_code, '00000') = l.postal_code

select 
    (select count(*) from stg_superstore) as staging_rows,
    (select count(*) from fact_orders) as fact_rows;