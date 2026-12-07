USE TalentScope;
GO
-- One row per job. Do not join multiple bridge tables into this view.
CREATE OR ALTER VIEW dbo.vw_jobs AS
SELECT p.job_id, p.company_id, COALESCE(c.name, p.company_name) AS company_name,
       p.title, p.location, p.formatted_work_type, p.formatted_experience_level,
       p.remote_status, p.annual_salary_usd, p.views, p.applies, p.sponsored,
       TRY_CONVERT(date, LEFT(p.listed_time_utc, 10), 23) AS listing_date
FROM dbo.postings p LEFT JOIN dbo.companies c ON p.company_id = c.company_id;
GO

CREATE OR ALTER VIEW dbo.vw_job_skills AS
SELECT DISTINCT j.job_id, s.skill_abr, s.skill_name
FROM dbo.job_skills j JOIN dbo.skills s ON j.skill_abr = s.skill_abr;
GO

CREATE OR ALTER VIEW dbo.vw_job_industries AS
SELECT DISTINCT j.job_id, i.industry_id, i.industry_name
FROM dbo.job_industries j JOIN dbo.industries i ON j.industry_id = i.industry_id;
GO

CREATE OR ALTER VIEW dbo.vw_job_benefits AS
SELECT DISTINCT job_id, [type], inferred FROM dbo.benefits;
GO

CREATE OR ALTER VIEW dbo.vw_salary_by_experience AS
SELECT DISTINCT formatted_experience_level,
       COUNT(*) OVER (PARTITION BY formatted_experience_level) AS salary_n,
       AVG(annual_salary_usd) OVER (PARTITION BY formatted_experience_level) AS avg_salary,
       PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY annual_salary_usd)
           OVER (PARTITION BY formatted_experience_level) AS median_salary
FROM dbo.postings WHERE annual_salary_usd IS NOT NULL;
GO
