USE TalentScope;
GO
-- 19. Top hiring companies
SELECT TOP 10 c.company_id, c.name, COUNT(*) AS jobs
FROM dbo.postings p JOIN dbo.companies c ON p.company_id = c.company_id
GROUP BY c.company_id, c.name ORDER BY jobs DESC;

-- 20. Company size and demand
SELECT c.company_size, COUNT(*) AS jobs FROM dbo.postings p
JOIN dbo.companies c ON p.company_id = c.company_id GROUP BY c.company_size ORDER BY jobs DESC;

-- 21. Top job industries
SELECT TOP 10 i.industry_id, i.industry_name, COUNT(DISTINCT j.job_id) AS jobs
FROM dbo.job_industries j JOIN dbo.industries i ON j.industry_id = i.industry_id
GROUP BY i.industry_id, i.industry_name ORDER BY jobs DESC;

-- 22. Top skill categories
SELECT TOP 10 s.skill_abr, s.skill_name, COUNT(DISTINCT j.job_id) AS jobs
FROM dbo.job_skills j JOIN dbo.skills s ON j.skill_abr = s.skill_abr
GROUP BY s.skill_abr, s.skill_name ORDER BY jobs DESC;

-- 23. Demand for skill categories by experience
SELECT p.formatted_experience_level, s.skill_name, COUNT(DISTINCT p.job_id) AS jobs
FROM dbo.postings p JOIN dbo.job_skills j ON p.job_id = j.job_id
JOIN dbo.skills s ON j.skill_abr = s.skill_abr
GROUP BY p.formatted_experience_level, s.skill_name ORDER BY jobs DESC;

-- 24. Industry salary (deduplicate job-industry pairs first)
WITH pairs AS (SELECT DISTINCT job_id, industry_id FROM dbo.job_industries)
SELECT i.industry_name, COUNT(*) AS salary_n, AVG(p.annual_salary_usd) AS avg_salary
FROM pairs j JOIN dbo.industries i ON j.industry_id = i.industry_id
JOIN dbo.postings p ON p.job_id = j.job_id
WHERE p.annual_salary_usd IS NOT NULL GROUP BY i.industry_id, i.industry_name
HAVING COUNT(*) >= 30 ORDER BY avg_salary DESC;

-- 25. Benefit types
SELECT [type], inferred, COUNT(DISTINCT job_id) AS jobs
FROM dbo.benefits GROUP BY [type], inferred ORDER BY jobs DESC;

-- 26. Latest employee snapshot for each company (ties kept)
WITH snapshots AS (
    SELECT *, DENSE_RANK() OVER (PARTITION BY company_id ORDER BY time_recorded DESC) AS snapshot_rank
    FROM dbo.employee_counts WHERE time_recorded IS NOT NULL
)
SELECT c.name, s.employee_count, s.follower_count, s.time_recorded
FROM snapshots s JOIN dbo.companies c ON s.company_id = c.company_id WHERE snapshot_rank = 1;

-- 27. Company specialties
SELECT TOP 10 speciality, COUNT(DISTINCT company_id) AS companies
FROM dbo.company_specialities WHERE speciality IS NOT NULL GROUP BY speciality ORDER BY companies DESC;
