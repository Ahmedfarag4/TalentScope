USE TalentScope;
GO
-- Expected counts are from the saved Python Data Export notebook.
SELECT table_name, actual_rows, expected_rows,
       CASE WHEN actual_rows = expected_rows THEN 'PASS' ELSE 'CHECK' END AS result
FROM (
    SELECT 'companies' AS table_name, COUNT_BIG(*) AS actual_rows, CAST(24473 AS bigint) AS expected_rows FROM dbo.companies
    UNION ALL
    SELECT 'industries' AS table_name, COUNT_BIG(*) AS actual_rows, CAST(422 AS bigint) AS expected_rows FROM dbo.industries
    UNION ALL
    SELECT 'skills' AS table_name, COUNT_BIG(*) AS actual_rows, CAST(35 AS bigint) AS expected_rows FROM dbo.skills
    UNION ALL
    SELECT 'postings' AS table_name, COUNT_BIG(*) AS actual_rows, CAST(123849 AS bigint) AS expected_rows FROM dbo.postings
    UNION ALL
    SELECT 'company_industries' AS table_name, COUNT_BIG(*) AS actual_rows, CAST(24375 AS bigint) AS expected_rows FROM dbo.company_industries
    UNION ALL
    SELECT 'company_specialities' AS table_name, COUNT_BIG(*) AS actual_rows, CAST(169367 AS bigint) AS expected_rows FROM dbo.company_specialities
    UNION ALL
    SELECT 'employee_counts' AS table_name, COUNT_BIG(*) AS actual_rows, CAST(35787 AS bigint) AS expected_rows FROM dbo.employee_counts
    UNION ALL
    SELECT 'benefits' AS table_name, COUNT_BIG(*) AS actual_rows, CAST(65393 AS bigint) AS expected_rows FROM dbo.benefits
    UNION ALL
    SELECT 'job_industries' AS table_name, COUNT_BIG(*) AS actual_rows, CAST(158963 AS bigint) AS expected_rows FROM dbo.job_industries
    UNION ALL
    SELECT 'job_skills' AS table_name, COUNT_BIG(*) AS actual_rows, CAST(205778 AS bigint) AS expected_rows FROM dbo.job_skills
    UNION ALL
    SELECT 'salaries' AS table_name, COUNT_BIG(*) AS actual_rows, CAST(36073 AS bigint) AS expected_rows FROM dbo.salaries
) AS counts;

-- These queries should return zero rows.
SELECT company_id, COUNT(*) AS duplicates FROM dbo.companies GROUP BY company_id HAVING COUNT(*) > 1 OR company_id IS NULL;
SELECT industry_id, COUNT(*) AS duplicates FROM dbo.industries GROUP BY industry_id HAVING COUNT(*) > 1 OR industry_id IS NULL;
SELECT skill_abr, COUNT(*) AS duplicates FROM dbo.skills GROUP BY skill_abr HAVING COUNT(*) > 1 OR skill_abr IS NULL;
SELECT job_id, COUNT(*) AS duplicates FROM dbo.postings GROUP BY job_id HAVING COUNT(*) > 1 OR job_id IS NULL;
SELECT salary_id, COUNT(*) AS duplicates FROM dbo.salaries GROUP BY salary_id HAVING COUNT(*) > 1 OR salary_id IS NULL;
SELECT job_id, annual_salary_usd FROM dbo.postings
WHERE annual_salary_usd IS NOT NULL
  AND (annual_salary_usd <= 0 OR currency IS NULL OR currency <> 'USD'
       OR compensation_type IS NULL OR compensation_type <> 'BASE_SALARY');
SELECT job_id, remote_allowed, remote_status FROM dbo.postings
WHERE remote_allowed IS NULL AND (remote_status IS NULL OR remote_status <> 'Unknown');

-- Foreign key checks: all counts should be zero.
SELECT 'postings.company_id' AS relationship, COUNT(*) AS orphan_rows
FROM dbo.postings c LEFT JOIN dbo.companies p ON c.company_id = p.company_id
WHERE c.company_id IS NOT NULL AND p.company_id IS NULL;
SELECT 'company_industries.company_id' AS relationship, COUNT(*) AS orphan_rows
FROM dbo.company_industries c LEFT JOIN dbo.companies p ON c.company_id = p.company_id
WHERE c.company_id IS NOT NULL AND p.company_id IS NULL;
SELECT 'company_specialities.company_id' AS relationship, COUNT(*) AS orphan_rows
FROM dbo.company_specialities c LEFT JOIN dbo.companies p ON c.company_id = p.company_id
WHERE c.company_id IS NOT NULL AND p.company_id IS NULL;
SELECT 'employee_counts.company_id' AS relationship, COUNT(*) AS orphan_rows
FROM dbo.employee_counts c LEFT JOIN dbo.companies p ON c.company_id = p.company_id
WHERE c.company_id IS NOT NULL AND p.company_id IS NULL;
SELECT 'benefits.job_id' AS relationship, COUNT(*) AS orphan_rows
FROM dbo.benefits c LEFT JOIN dbo.postings p ON c.job_id = p.job_id
WHERE c.job_id IS NOT NULL AND p.job_id IS NULL;
SELECT 'job_industries.job_id' AS relationship, COUNT(*) AS orphan_rows
FROM dbo.job_industries c LEFT JOIN dbo.postings p ON c.job_id = p.job_id
WHERE c.job_id IS NOT NULL AND p.job_id IS NULL;
SELECT 'job_skills.job_id' AS relationship, COUNT(*) AS orphan_rows
FROM dbo.job_skills c LEFT JOIN dbo.postings p ON c.job_id = p.job_id
WHERE c.job_id IS NOT NULL AND p.job_id IS NULL;
SELECT 'salaries.job_id' AS relationship, COUNT(*) AS orphan_rows
FROM dbo.salaries c LEFT JOIN dbo.postings p ON c.job_id = p.job_id
WHERE c.job_id IS NOT NULL AND p.job_id IS NULL;
SELECT 'job_industries.industry_id' AS relationship, COUNT(*) AS orphan_rows
FROM dbo.job_industries c LEFT JOIN dbo.industries p ON c.industry_id = p.industry_id
WHERE c.industry_id IS NOT NULL AND p.industry_id IS NULL;
SELECT 'job_skills.skill_abr' AS relationship, COUNT(*) AS orphan_rows
FROM dbo.job_skills c LEFT JOIN dbo.skills p ON c.skill_abr = p.skill_abr
WHERE c.skill_abr IS NOT NULL AND p.skill_abr IS NULL;
