USE TalentScope;
GO
-- USD base salary estimates only; missing salaries are excluded.
-- 11. Salary availability
SELECT COUNT(annual_salary_usd) AS salary_observations, COUNT(*) AS total_jobs,
       100.0 * COUNT(annual_salary_usd) / NULLIF(COUNT(*), 0) AS salary_coverage_pct
FROM dbo.postings;

-- 12. Average, minimum and maximum annual salary
SELECT AVG(annual_salary_usd) AS avg_salary, MIN(annual_salary_usd) AS min_salary,
       MAX(annual_salary_usd) AS max_salary FROM dbo.postings;

-- 13. Median salary
SELECT DISTINCT PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY annual_salary_usd) OVER () AS median_salary
FROM dbo.postings WHERE annual_salary_usd IS NOT NULL;

-- 14. Salary by experience
SELECT formatted_experience_level, COUNT(annual_salary_usd) AS salary_n, AVG(annual_salary_usd) AS avg_salary
FROM dbo.postings WHERE annual_salary_usd IS NOT NULL
GROUP BY formatted_experience_level ORDER BY avg_salary DESC;

-- 15. Median salary by experience
SELECT DISTINCT formatted_experience_level,
       COUNT(*) OVER (PARTITION BY formatted_experience_level) AS salary_n,
       PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY annual_salary_usd)
       OVER (PARTITION BY formatted_experience_level) AS median_salary
FROM dbo.postings WHERE annual_salary_usd IS NOT NULL ORDER BY median_salary DESC;

-- 16. Salary by work type
SELECT formatted_work_type, COUNT(*) AS salary_n, AVG(annual_salary_usd) AS avg_salary
FROM dbo.postings WHERE annual_salary_usd IS NOT NULL GROUP BY formatted_work_type;

-- 17. Highest average salary titles (at least 30 observations)
SELECT TOP 10 title, COUNT(*) AS salary_n, AVG(annual_salary_usd) AS avg_salary
FROM dbo.postings WHERE annual_salary_usd IS NOT NULL AND title IS NOT NULL
GROUP BY title HAVING COUNT(*) >= 30 ORDER BY avg_salary DESC;

-- 18. Salary by remote status
SELECT remote_status, COUNT(*) AS salary_n, AVG(annual_salary_usd) AS avg_salary
FROM dbo.postings WHERE annual_salary_usd IS NOT NULL GROUP BY remote_status;
