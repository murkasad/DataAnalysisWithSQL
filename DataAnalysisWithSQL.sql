USE NorthWind
GO

--check data and possible redundanices
SELECT * FROM Customers
select * from CustomerDemographics
select * from CustomerCustomerDemo
select * from shippers
select distinct(ContactTitle) from customers
select * from employees
select * from EmployeeTerritories
select * from Territories
select * from region
SELECT * FROM PRODUCTS
select * from orders
select count(*) from customers
select count(distinct(address)) from customers

--remove unneccesary columns
alter table EMPLOYEES
drop column Photo;

--remove empty tables:
drop table CustomerCustomerDemo
drop table CustomerDemographics

--create an address table  to normalize the customers table, to avoid any future duplication of addresses
create table Address(
"AddressID" INT IDENTITY(1,1) PRIMARY KEY , --IDENTITY(1,1) TO AUTOINDEX WHILE INSERTING ANY ROWS
"CustomerID" nchar (5),
"Address" nvarchar (60), 
"City" nvarchar (15), 
"Region" nvarchar (15), 
"PostalCode" nvarchar (10), 
"Country" nvarchar (15) NULL ,
foreign key (CustomerID) REFERENCES Customers(CustomerID)
);

--copy address information from customers to the address table
insert into address(customerid, address, city, region, postalcode, country)
select customerid, address, city, region, postalcode, country from customers;

select * from address

--add address id in customers table
select * from customers 

--add foreign key constraint in customers table
alter table customers
add "AddressID" INT
constraint AddressID foreign key references address(AddressID);

--insert addressid from address table to customers table
update customers
set customers.addressid=Address.addressid
from customers join address on customers.CustomerID=Address.customerid

select * from customers

--drop the address related columns from address table
alter table customers
drop column address, city,region, postalcode, country;

--DROP INDEX City ON Customers; index causing not to delete city
--DROP INDEX region ON Customers
--DROP INDEX postalcode ON Customers

select * from customers
select distinct(country) from Address;


--q1. Retrieve all customers from Canada
select c.CompanyName from customers c join address ad
on c.customerid=ad.customerid

--q2. Retrieve all orders placed in 1997, sorted by OrderDate
select * from orders
where OrderDate between '1997-01-01 00:00:00.000' and '1997-01-01 23:59:59.000'
order by orderdate

--q3. Retrieve top 5 most expensive products
select top 5 productname, unitprice from products
order by unitprice desc

--q4.Count of customers per country
select count(c.CompanyName) as CustomerName,ad.Country 
from customers c join address ad
on c.customerid=ad.customerid
group by ad.country

--q5.Total sales per customer
select c.customerid, sum(od.unitprice*od.quantity) as Revenue
from customers c
join Orders o on c.customerid=o.customerid
join "Order Details" od on o.orderid=od.orderid
group by c.CustomerID

--q6.List products with units in stock < 20
select ProductName from products
where unitsinstock<20

--q7. Count orders for a specific customer: ALFKI
select c.customerid,count(o.OrderID) as TotalOrders from Orders o join customers c
on c.customerid=o.customerid
where c.customerid='ALFKI'
group by c.customerid;

--q8. Transaction example: Insert a new customer with commit
BEGIN TRANSACTION
GO

insert into customers(CustomerID,CompanyName,ContactName,ContactTitle,AddressID)
values('MURK1','Murk Asad','Maria Anders','Sales Representative',1)

COMMIT

select * from customers where customerid='MURK1'

--q9. Transaction example: Update the new customer with rollback
BEGIN TRANSACTION
GO

UPDATE CUSTOMERS
SET CUSTOMERID='MURK2'
WHERE COMPANYNAME='Murk Asad'

select * from customers where companyname='Murk Asad'

rollback

select * from customers where companyname='Murk Asad'

--q10. Average unit price per category
select ct.CategoryName,avg(od.Unitprice) as AVG_UnitPrice from "Order Details" od
join products p on p.productid=od.productid
join categories ct on p.CategoryID=ct.categoryid
group by ct.CategoryName

-----------------------------------------------------------------------------
--Q5. SECURITY QUESTIONS: CHECK

--create login
create login MurkAsad with password='password123'
create login ProfSijuPhilip with password='password456'

--create db user
use northwind
go

create user MurkAsad for login MurkAsad;
create user ProfSijuPhilip for login ProfSijuPhilip;

--grant different access rights to customers table
Grant select(customerid, companyname) on customers to MurkAsad;
Grant select(customerid) on customers to ProfSijuPhilip;

--testaccess
execute as user='MurkAsad'
select ContactTitle from dbo.customers

revert

