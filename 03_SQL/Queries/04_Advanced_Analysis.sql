USE TalentScope;
GO
-- 28. Rank companies by number of postings
WITH company_jobs AS (
    SELECT company_id, COUNT(*) AS jobs FROM dbo.postings
    WHERE company_id IS NOT NULL GROUP BY company_id
)
SELECT c.name, j.jobs, DENSE_RANK() OVER (ORDER BY j.jobs DESC) AS hiring_rank
FROM company_jobs j JOIN dbo.companies c ON j.company_id = c.company_id ORDER BY hiring_rank;

-- 29. Most requested skill categories per experience level
WITH skill_demand AS (
    SELECT p.formatted_experience_level, s.skill_name, COUNT(DISTINCT p.job_id) AS jobs
    FROM dbo.postings p JOIN dbo.job_skills j ON p.job_id = j.job_id
    JOIN dbo.skills s ON j.skill_abr = s.skill_abr
    GROUP BY p.formatted_experience_level, s.skill_name
), ranked AS (
    SELECT *, DENSE_RANK() OVER (PARTITION BY formatted_experience_level ORDER BY jobs DESC) AS skill_rank
    FROM skill_demand
)
SELECT * FROM ranked WHERE skill_rank <= 5 ORDER BY formatted_experience_level, skill_rank;

-- 30. Day-to-day listing counts (previous observed day)
WITH daily AS (
    SELECT TRY_CONVERT(date, LEFT(listed_time_utc, 10), 23) AS listing_date, COUNT(*) AS jobs
    FROM dbo.postings WHERE TRY_CONVERT(date, LEFT(listed_time_utc, 10), 23) IS NOT NULL
    GROUP BY TRY_CONVERT(date, LEFT(listed_time_utc, 10), 23)
)
SELECT listing_date, jobs, LAG(jobs) OVER (ORDER BY listing_date) AS previous_observed_day_jobs
FROM daily ORDER BY listing_date;

-- 31. Application/view ratio for records with valid counts only
SELECT formatted_work_type, COUNT(*) AS observed_jobs,
       SUM(applies) / NULLIF(SUM(views), 0) AS application_view_ratio
FROM dbo.postings WHERE views > 0 AND applies >= 0 AND applies <= views
GROUP BY formatted_work_type;

-- 32. Listings with above-average annual USD salary
SELECT job_id, title, annual_salary_usd FROM dbo.postings
WHERE annual_salary_usd > (SELECT AVG(annual_salary_usd) FROM dbo.postings)
ORDER BY annual_salary_usd DESC;
