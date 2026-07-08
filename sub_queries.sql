-- ==========================================
-- SQL - SUBQUERIES (PART 1)
-- ==========================================

DROP DATABASE IF EXISTS subquery;

CREATE DATABASE subquery;

USE subquery;

-- ==========================================
-- CREATE TABLES
-- ==========================================

CREATE TABLE departments(
    id INT PRIMARY KEY,
    department_name VARCHAR(50),
    location VARCHAR(50)
);

CREATE TABLE employees(
    id INT PRIMARY KEY,
    name VARCHAR(50),
    salary DECIMAL(10,2),
    department_id INT,
    FOREIGN KEY(department_id)
    REFERENCES departments(id)
);

-- ==========================================
-- INSERT DATA
-- ==========================================

INSERT INTO departments VALUES
(1,'Engineering','Hyderabad'),
(2,'HR','Bangalore'),
(3,'Sales','Hyderabad'),
(4,'Finance','Chennai');

INSERT INTO employees VALUES
(1,'Alice',50000,1),
(2,'Bob',60000,1),
(3,'Charlie',70000,2),
(4,'David',55000,2),
(5,'Eva',80000,3),
(6,'Frank',45000,3),
(7,'Grace',90000,4),
(8,'Henry',65000,4),
(9,'sweety',64375,1);


SELECT * FROM departments;
SELECT * FROM employees;

select avg(salary) from employees;

-- give me employees whose salary is higher than the average

select * from employees
where
salary > avg(salary);

-- ==========================================
-- WHY SUBQUERIES?
-- ==========================================

-- CEO: Show employees earning more than the company average.

SELECT AVG(salary)
FROM employees;

SELECT name,salary
FROM employees
WHERE salary > 64375;

select * from employees
where
salary > (select avg(salary) from employees);


SELECT name,salary
FROM employees
WHERE salary > (
    SELECT AVG(salary)
    FROM employees
);

-- ==========================================
-- SCALAR SUBQUERY
-- ==========================================

-- CEO: Show employees earning more than the company average.

SELECT name,salary
FROM employees
WHERE salary > (
    SELECT AVG(salary)
    FROM employees
);

------------------------------------------------

-- HR: Show the highest paid employee.


select max(salary) from employees;

select * from employees
where
salary = (select min(salary) from employees);


SELECT name,salary
FROM employees
WHERE salary = (
    SELECT MAX(salary)
    FROM employees
);

------------------------------------------------

-- Finance: Show the lowest paid employee.

SELECT name,salary
FROM employees
WHERE salary = (
    SELECT MIN(salary)
    FROM employees
);

------------------------------------------------

-- HR: Show employees earning more than the minimum salary.
select * from employees
where
salary > (select min(salary) from employees);

SELECT name,salary
FROM employees
WHERE salary > (
    SELECT MIN(salary)
    FROM employees
);

------------------------------------------------

-- CEO: Show employees earning less than the highest salary.

SELECT name,salary
FROM employees
WHERE salary < (
    SELECT MAX(salary)
    FROM employees
);

------------------------------------------------

-- HR: Show employees earning exactly the average salary.

SELECT name,salary
FROM employees
WHERE salary = (
    SELECT AVG(salary)
    FROM employees
);

-- ==========================================
-- MULTI ROW SUBQUERY
-- ==========================================

-- HR: Show employees working in Hyderabad departments.

select * from departments;
select * from employees;
select id from departments where location = 'Hyderabad';

select * from employees
where department_id in 
(select id from
departments
where location = 'Hyderabad');

select id from departments where location = 'Hyderabad';



SELECT name
FROM employees
WHERE department_id IN (
    SELECT id
    FROM departments
    WHERE location='Hyderabad'
);

------------------------------------------------

-- HR: Show employees working in Engineering or Sales.
select * from departments;

select id from
departments
where department_name in ('Engineering','Sales'); 

select * from employees
where
department_id in (select id from
departments
where department_name in ('Engineering','Sales') );





SELECT name
FROM employees
WHERE department_id IN (
    SELECT id
    FROM departments
    WHERE department_name IN ('Engineering','Sales')
);

------------------------------------------------

-- Management: Show employees working in Bangalore departments.
select id
from departments
where location = 'Bangalore';


select * from departments;

select e.*, d.department_name
from employees e
join departments d
on e.department_id = d.id
where e.department_id in
(select id
from departments
where location = 'Bangalore');



SELECT name
FROM employees
WHERE department_id IN (
    SELECT id
    FROM departments
    WHERE location='Bangalore'
);

------------------------------------------------

-- HR: Show employees working in departments with ID greater than 1.

SELECT name
FROM employees
WHERE department_id IN (
    SELECT id
    FROM departments
    WHERE id > 1
);

------------------------------------------------

-- Finance: Show employees working in Chennai departments.

SELECT name
FROM employees
WHERE department_id IN (
    SELECT id
    FROM departments
    WHERE location='Chennai'
);

------------------------------------------------

-- Show why '=' cannot be used.

SELECT name
FROM employees
WHERE department_id = (
    SELECT id
    FROM departments
    WHERE location='Hyderabad'
);

-- ==========================================
-- CORRELATED SUBQUERY
-- ==========================================

-- Show average salary of every department.
select * from employees;


SELECT department_id,
AVG(salary)
FROM employees
GROUP BY department_id;

------------------------------------------------

-- HR Manager: Show employees earning more than their own department average.

SELECT e1.name,
       e1.salary
FROM employees e1
WHERE e1.salary > (
    SELECT AVG(e2.salary)
    FROM employees e2
    WHERE e2.department_id = e1.department_id
);

------------------------------------------------

-- Department Heads: Show highest paid employee in every department.

SELECT e1.name,
       e1.salary
FROM employees e1
WHERE e1.salary = (
    SELECT MAX(e2.salary)
    FROM employees e2
    WHERE e2.department_id = e1.department_id
);

------------------------------------------------

-- HR: Show lowest paid employee in every department.

SELECT e1.name,
       e1.salary
FROM employees e1
WHERE e1.salary = (
    SELECT MIN(e2.salary)
    FROM employees e2
    WHERE e2.department_id = e1.department_id
);

------------------------------------------------

-- CEO: Show employees earning above their department average but below the company average.

SELECT e1.name,
       e1.salary
FROM employees e1
WHERE e1.salary > (
    SELECT AVG(e2.salary)
    FROM employees e2
    WHERE e2.department_id = e1.department_id
)
AND e1.salary < (
    SELECT AVG(salary)
    FROM employees
);

------------------------------------------------

-- HR: Show employees earning exactly the department average.

SELECT e1.name,
       e1.salary
FROM employees e1
WHERE e1.salary = (
    SELECT AVG(e2.salary)
    FROM employees e2
    WHERE e2.department_id = e1.department_id
);

------------------------------------------------

-- Demonstrate department-wise averages.

SELECT AVG(salary)
FROM employees
WHERE department_id = 1;

SELECT AVG(salary)
FROM employees
WHERE department_id = 2;

SELECT AVG(salary)
FROM employees
WHERE department_id = 3;

SELECT AVG(salary)
FROM employees
WHERE department_id = 4;