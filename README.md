Global Tech Job Market & Salary Analysis: From Flat File to Relational Database
Author: Okoli Ifechukwu Chinwe
Tools Used: MySQL, GitHub
Dataset: Data Science Salaries 2023 (via Kaggle)
Project Overview
In the real world, data rarely arrives perfectly formatted. This project demonstrates the end-to-end process of taking a flat, denormalized CSV file of global tech salaries and engineering it into a structured relational database.
Beyond simple querying, this project highlights database architecture, data normalization, and the use of advanced SQL techniques (CTEs, Window Functions, and Complex Joins) to extract actionable insights regarding compensation trends, the premium on remote work, and company sizing impacts.
The Challenge: Database Normalization
The raw data provided a classic engineering challenge: it was a single, flat table containing heavy, repetitive text data (e.g., repeating the string Senior Data Scientist hundreds of times). Importing and querying this directly is inefficient and prone to anomaly errors.
The Solution: I applied database normalization principles to break the flat file into three distinct, connected tables, reducing redundancy and optimizing query performance.
Database Architecture (Schema)
I designed a star-schema-inspired structure consisting of two dimension (dictionary) tables and one central fact table:
1. jobs (Dimension): Stores unique roles and experience levels.
2. companies (Dimension): Stores unique company locations and size categories.
3. compensation (Fact): The central vault containing the actual salary figures, linked to the dimension tables via Foreign Keys (job_id and company_id).
4. 
(View the database_setup.sql file in this repo for the exact CREATE TABLE and INSERT INTO ... SELECT DISTINCT scripts used to build this architecture)

Key Analytical Insights & SQL Highlights
To analyze the data, I utilized JOINs to dynamically reconstruct the relationships. Here are a few highlighted queries demonstrating my technical approach:
1. Identifying the Salary Gap (Aggregations & Grouping)
Which job title has the most extreme gap between its highest and lowest paid employee?

SELECT j.job_title, (MAX(c.salary_in_usd) - MIN(c.salary_in_usd)) AS salary_gap
FROM compensation c
JOIN jobs j ON c.job_id = j.job_id
GROUP BY j.job_title
ORDER BY salary_gap DESC
LIMIT 1;

2. Salary Market Standards (Window Functions)
Ranking all salaries from highest to lowest, restarting the rank for each different experience level to identify top earners per bracket.

SELECT 
    j.experience_level, 
    c.salary_in_usd, 
    RANK() OVER(PARTITION BY j.experience_level ORDER BY c.salary_in_usd DESC) AS salary_rank
FROM compensation c
JOIN jobs j ON c.job_id = j.job_id;

3. Geographic Pay Trends (Common Table Expressions)
Calculating the average salary per company location, then filtering to output only the locations paying above the global baseline.

WITH LocationAverages AS (
    SELECT comp.company_location, AVG(c.salary_in_usd) AS avg_loc_salary
    FROM compensation c
    JOIN companies comp ON c.company_id = comp.company_id
    GROUP BY comp.company_location
)
SELECT company_location, avg_loc_salary
FROM LocationAverages
WHERE avg_loc_salary > (SELECT AVG(salary_in_usd) FROM compensation);

Lessons Learned
Applying the rigorous documentation habits I developed during my previous real estate market analysis project was vital here. The biggest takeaway from this specific build was understanding how SELECT DISTINCT functions as a powerful pipeline to populate normalized tables automatically, saving countless hours of manual data entry while preserving the integrity of the core fact table.
Next Steps
The backend architecture is complete and the analytical queries have been verified. The next phase of this project will involve connecting this MySQL database directly to Power BI. I will be building an interactive dashboard featuring What-If scenario modeling and geographic heatmaps to visualize these salary trends dynamically.
If you are a recruiter or hiring manager looking for a data analyst who understands both the engineering backend and the analytical frontend, let's connect!

* LinkedIn: http://linkedin.com/in/ife-okoli
* Medium:  https://medium.com/@ifechukwuokoli97
