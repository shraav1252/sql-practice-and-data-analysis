SELECT * 
FROM parks_and_recreation.employee_demographics

SELECT  AVG(salary) AS avg_salary, dept_id, first_name
FROM employee_salary
WHERE first_name LIKE '%a%'
GROUP BY dept_id, first_name
HAVING AVG(salary) > 50000
LIMIT 3
------------------

SELECT *
FROM employee_demographics;

SELECT * 
FROM employee_salary;


SELECT *
FROM employee_demographics AS dem
INNER JOIN employee_salary AS sal
ON dem.employee_id = sal.employee_id
INNER JOIN parks_departments AS pd
ON sal.dept_id = pd.department_id
;

SELECT *
FROM parks_departments;

SELECT *
FROM employee_demographics AS dem
RIGHT JOIN employee_salary AS sal
ON dem.employee_id = sal.employee_id
;

-- self join --

SELECT *
FROM employee_salary emp1
JOIN employee_salary emp2
ON emp1.employee_id + 1 = emp2.employee_id

-- union allows rows to combine together --

SELECT first_name, last_name
FROM employee_demographics
UNION DISTINCT
SELECT first_name, last_name
FROM employee_salary
;

SELECT first_name, last_name, 'Old Man' AS Label
FROM employee_demographics
WHERE age > 40 AND gender = 'Male'
UNION
SELECT first_name, last_name, 'Old Lady' AS Label
FROM employee_demographics
WHERE age > 40 AND gender = 'Female'
UNION 
SELECT first_name, last_name, 'Highly Paid' AS Label
FROM employee_salary
WHERE salary > 70000
ORDER BY first_name, last_name 
;


-- STRING FUNCTIONS --

SELECT TRIM('   sky   ');
SELECT LTRIM('   sky   ');

-- substring 3rd pos, 2 char --
SELECT first_name, LEFT(first_name, 4), SUBSTRING(first_name, 3, 2)
FROM employee_demographics;

SELECT first_name, REPLACE(first_name, 'a', 'z')
FROM employee_demographics;

SELECT first_name, LOCATE('An', first_name)
FROM employee_demographics;

SELECT first_name, last_name, CONCAT(first_name, ' ', last_name) AS full_name
FROM employee_demographics;


-- CASE STATEMENTS --

SELECT first_name, last_name, age,
CASE
	WHEN age <= 30 THEN 'Young'
    WHEN age BETWEEN 31 AND 50 THEN 'Old'
END
FROM employee_demographics;

-- CASE: Pay Increase and Bonus 
-- < 50000 = 5%
-- > 50000 = 7%
-- Finance = 10% Bonus

SELECT first_name, last_name, salary,
CASE
	WHEN salary < 50000 THEN salary + (salary * 0.05) 
    WHEN salary > 50000 THEN salary * 1.07
END AS new_salary,
CASE
	WHEN dept_id = 6 THEN salary * .10
END AS Bonus
FROM employee_salary;


-- SUBQUERIES --

SELECT gender, AVG(age), MAX(age), MIN(age), COUNT(age)
FROM employee_demographics
GROUP BY gender;

SELECT gender, AVG(`MAX(age)`)
FROM
(SELECT gender, AVG(age), MAX(age), MIN(age), COUNT(age)
FROM employee_demographics
GROUP BY gender) AS agg_table
GROUP BY gender;


-- WINDOW FUNCTIONS --
-- They are like groupby but it doesn't roll everything into one row when grouping
-- It allows us to look at a partition or a group but they each keep their own unique rows in their output 
    
SELECT dem.first_name, dem.last_name, gender, AVG(salary) OVER(PARTITION BY gender)
FROM employee_demographics AS dem
JOIN employee_salary AS sal
	ON dem.employee_id = sal.employee_id;
    
SELECT dem.first_name, dem.last_name, gender, salary, SUM(salary) OVER(PARTITION BY gender ORDER BY dem.employee_id) AS rolling_total
FROM employee_demographics AS dem
JOIN employee_salary AS sal
	ON dem.employee_id = sal.employee_id;
    
SELECT dem.employee_id, dem.first_name, dem.last_name, gender, salary, 
ROW_NUMBER() OVER(PARTITION BY gender ORDER BY salary DESC) AS row_num,
RANK() OVER(PARTITION BY gender ORDER BY salary DESC) AS rank_num,
DENSE_RANK() OVER(PARTITION BY gender ORDER BY salary DESC) AS dense_rank_num
FROM employee_demographics AS dem
JOIN employee_salary AS sal
	ON dem.employee_id = sal.employee_id;
    
    
-- CTEs COMMON TABLE EXPRESSION --
-- They are mostly useful for formatting, better readability and they are temporary tables, like you can't use it again outside of CTE --

WITH CTE_Example AS
(
SELECT gender, AVG(age) avg_age, AVG(salary) AS avg_sal, MAX(age) max_age, MIN(age) min_age, COUNT(age) count_age
FROM employee_demographics dem
JOIN employee_salary sal
    ON dem.employee_id = sal.employee_id
GROUP BY gender
)
SELECT AVG(avg_sal)
FROM CTE_Example;

WITH CTE_Example AS
(
SELECT employee_id, first_name, gender, birth_date
FROM employee_demographics
WHERE birth_date > '1985-01-01'
),
CTE_Example2 AS
(
SELECT employee_id, salary
FROM employee_salary
WHERE salary > 50000
)
SELECT *
FROM CTE_Example
JOIN CTE_Example2
    ON CTE_Example.employee_id = CTE_Example2.employee_id
;


-- TEMPORARY TABLES --
-- It creates a temporary table that can't be used again after a session --

CREATE TEMPORARY TABLE temp_table
(first_name VARCHAR(50),
last_name VARCHAR(50),
fav_movie VARCHAR(100)
);

INSERT INTO temp_table
VALUES('Shraavya', 'Mallaram', 'Dont say good luck');

SELECT * FROM
temp_table;

-- 2nd way --
CREATE TEMPORARY TABLE salary_over_50k
SELECT * FROM employee_salary
WHERE salary >= 50000;

SELECT * 
FROM salary_over_50k;


-- STORED PROCEDURES --

CREATE PROCEDURE large_salaries()
SELECT * 
FROM employee_salary
WHERE salary >= 50000;

CALL large_salaries();

DELIMITER //
CREATE PROCEDURE large_salaries3()
BEGIN
     SELECT * FROM employee_salary
     WHERE salary >= 50000;
     SELECT * FROM employee_salary
     WHERE salary >= 10000;
END //
DELIMITER ;

CALL large_salaries3();

DELIMITER //
CREATE PROCEDURE large_salaries5(random_param INT)
BEGIN
     SELECT salary
     FROM employee_salary
     WHERE employee_id = random_param;
END //
DELIMITER ;

CALL large_salaries4(1);


-- TRIGGERS AND EVENTS --
-- Trigger is a block of code that executes automatically when an event takes place on a specific table --

DELIMITER //
CREATE TRIGGER employee_insert
AFTER INSERT ON employee_salary
FOR EACH ROW 
BEGIN 
     INSERT INTO employee_demographics(employee_id, first_name, last_name)
     VALUES (NEW.employee_id, NEW.first_name, NEW.last_name);
END //
DELIMITER ;

SELECT *
FROM employee_salary;

INSERT INTO employee_salary(employee_id, first_name, last_name, occupation, salary, dept_id)
VALUES (13, 'Shrav', 'Ralph', 'Entertainment', '85000', NULL); 

SELECT *
FROM employee_demographics;

-- EVENTS --
-- An event takes place when its scheduled --

DELIMITER //
CREATE EVENT delete_retirees
ON SCHEDULE EVERY 30 SECOND
DO
BEGIN
	DELETE FROM employee_demographics
    WHERE age >= 60;
END //
DELIMITER ;

SHOW VARIABLES LIKE 'event%';







