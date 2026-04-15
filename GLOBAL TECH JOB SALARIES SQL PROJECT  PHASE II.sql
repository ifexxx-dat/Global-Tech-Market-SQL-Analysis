CREATE DATABASE tech_jobs;
USE tech_jobs;

SELECT *
FROM Raw_salaries;

-- to split into 3 tables and join them, we created a job_id prmary key and used auto increment to automatically
-- add a new number for each row of data
CREATE TABLE jobs (
    job_id INT AUTO_INCREMENT PRIMARY KEY,
    job_title VARCHAR(100),
    experience_level VARCHAR(50),
    employment_type VARCHAR(50)
);

INSERT INTO jobs (job_title, experience_level, employment_type)
SELECT DISTINCT job_title, experience_level, employment_type
FROM raw_salaries;

 CREATE TABLE companies (
    company_id INT AUTO_INCREMENT PRIMARY KEY,
    company_location VARCHAR(50),
    company_size VARCHAR(50)
);

INSERT INTO companies (company_location, company_size)
SELECT DISTINCT company_location, company_size
FROM raw_salaries;

CREATE TABLE compensation (
    comp_id INT AUTO_INCREMENT PRIMARY KEY,
    job_id INT,
    company_id INT,
    work_year INT,
    salary_in_usd INT,
    remote_ratio INT
);

INSERT INTO compensation (job_id, company_id, work_year, salary_in_usd, remote_ratio)
SELECT 
    j.job_id,
    c.company_id,
    r.work_year,
    r.salary_in_usd,
    r.remote_ratio
FROM raw_salaries r
JOIN jobs j 
    ON r.job_title = j.job_title 
    AND r.experience_level = j.experience_level
JOIN companies c 
    ON r.company_location = c.company_location 
    AND r.company_size = c.company_size;
    
SELECT * 
FROM jobs; 

SELECT * 
FROM companies; 

SELECT * 
FROM compensation; 


-- 1. obtain the unique experience levels from the data set
SELECT DISTINCT experience_level
FROM jobs; 

-- 2. Find all compensation records from 2023
SELECT * 
FROM compensation 
WHERE work_year = 2023 ;

-- 3. FIND THE TOP 10 HIGHEST INDIVIDUAL SALARIES PAID IN USD  
SELECT salary_in_usd
FROM compensation
ORDER BY salary_in_usd DESC
LIMIT 10;

-- 4. how many total compensaton records exist in the vault table
SELECT COUNT(comp_id) AS total_records
FROM compensation;

-- or select count(*) from compensation

-- 5. what is the overall average tech salary in usa regardless of ttle or location
SELECT AVG(salary_in_usd) AS Average_tech_salary
FROM compensation;

-- 6. find all compny records located specifically in the use
SELECT * 
FROM companies
WHERE company_location = 'US';

-- 7. Show a list of all job titles with hteir corresponding salaries
SELECT job_title, salary_in_usd
FROM jobs j
JOIN compensation c ON j.job_id = c.job_id;

-- 8. What is the average salary for the role of data analyst
SELECT AVG(salary_in_usd) AS Aver_sal_Data_analyst, job_title
FROM jobs j
JOIN compensation c ON j.job_id = c.job_id
WHERE job_title = 'Data Analyst';

-- 9. how many salary records are there for each company size
SELECT COUNT(salary_in_usd), company_size
FROM compensation c
join companies cp ON c.company_id = cp.company_id
GROUP BY company_size;

-- 10. What is the average salary for full time  roles where remote ratio = 100
SELECT AVG(salary_in_usd) AS Avg_remote, employment_type
FROM jobs j
JOIN compensation c ON j.job_id = c.job_id
WHERE employment_type = 'FT' AND remote_ratio = 100;

-- 11. Find the 5 highest paying job_titles on Average
SELECT job_title, salary_in_usd
FROM jobs j
JOIN compensation c ON j.job_id = c.job_id
GROUP BY salary_in_usd, job_title
ORDER BY salary_in_usd DESC
LIMIT 5;

-- 12. WHAT COMPANY PAYES AN AVERAGE SALARY > 120,000
SELECT cp.company_id, avg(salary_in_usd) AS avg_salary
FROM companies cp 
JOIN compensation c ON cp.company_id = c.company_id
GROUP BY cp.company_id
HAVING avg(salary_in_usd) > 120000 ;

-- 13. show the minimum and maximum salary for each experience level
SELECT min(salary_in_usd) AS lowest_pay, max(salary_in_usd) AS highest_pay, experience_level
FROM compensation c
Join jobs j ON c.job_id = j.job_id
GROUP BY experience_level;

-- 14. FIND ALL THE SALARIES THAT ARE HIGHER THAN THE OVERALL GLOBAL AVERAGE SALARY
SELECT salary_in_usd
FROM compensation
WHERE salary_in_usd > (
SELECT avg(salary_in_usd)
FROM compensation);

-- 15. TRACK THE YEAR OVER YEAR AVERAGE SALARY TREND SPECIFICALLY FOR DATA ENGINEER ROLES
SELECT work_year, avg(salary_in_usd) AS avg_salary
FROM compensation c
join jobs j ON c.job_id = j.job_id
WHERE job_title = 'Data Engineer'
GROUP BY work_year
ORDER BY work_year ASC;

-- 16. find the job title that has the most extreme gap between its highest and lowest paid employees
SELECT job_title, max(salary_in_usd) - min(salary_in_usd) AS salary_gap
FROM jobs j
Join compensation c ON j.job_id = c.job_id
GROUP BY job_title 
ORDER BY salary_gap DESC
LIMIT 1;

-- 17. Rank salaries from highest to lowest restarting the rank for each different experience level
SELECT salary_in_usd, experience_level, RANK() OVER(PARTITION BY experience_level ORDER BY salary_in_usd DESC) 
AS salary_rank
FROM jobs j
Join compensation c ON j.job_id = c.job_id

-- 18. What percentage of roles at large L are fully remote
SELECT 
    (SUM(CASE WHEN c.remote_ratio = 100 THEN 1 ELSE 0 END) * 100.0 / COUNT(*)) AS pct_fully_remote
FROM compensation c
JOIN companies comp 
    ON c.company_id = comp.company_id
WHERE comp.company_size = 'L';

-- 19.Use a cte to calculate average salary per company location query the cte to pull out only the locatio paying
-- above average
WITH LocationAverages AS (
    SELECT comp.company_location, AVG(c.salary_in_usd) AS avg_loc_salary
    FROM compensation c
    JOIN companies comp 
        ON c.company_id = comp.company_id
    GROUP BY comp.company_location
)
SELECT company_location, avg_loc_salary
FROM LocationAverages
WHERE avg_loc_salary > (
    SELECT AVG(salary_in_usd) 
    FROM compensation
);