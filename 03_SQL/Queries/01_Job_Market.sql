USE TalentScope;
GO
-- 1. Total job postings
SELECT COUNT(*) AS total_jobs FROM dbo.postings;

-- 2. Companies with job postings
SELECT COUNT(DISTINCT company_id) AS hiring_companies FROM dbo.postings;

-- 3. Top job titles
SELECT TOP 10 title, COUNT(*) AS jobs FROM dbo.postings
WHERE title IS NOT NULL GROUP BY title ORDER BY jobs DESC;

-- 4. Work types
SELECT formatted_work_type, COUNT(*) AS jobs FROM dbo.postings
GROUP BY formatted_work_type ORDER BY jobs DESC;

-- 5. Experience levels
SELECT formatted_experience_level, COUNT(*) AS jobs FROM dbo.postings
GROUP BY formatted_experience_level ORDER BY jobs DESC;

-- 6. Remote status (unknown is separate)
SELECT remote_status, COUNT(*) AS jobs FROM dbo.postings GROUP BY remote_status;

-- 7. Top locations
SELECT TOP 10 location, COUNT(*) AS jobs FROM dbo.postings
WHERE location IS NOT NULL GROUP BY location ORDER BY jobs DESC;

-- 8. Daily listings in UTC
SELECT TRY_CONVERT(date, LEFT(listed_time_utc, 10), 23) AS listing_date, COUNT(*) AS jobs
FROM dbo.postings WHERE TRY_CONVERT(date, LEFT(listed_time_utc, 10), 23) IS NOT NULL
GROUP BY TRY_CONVERT(date, LEFT(listed_time_utc, 10), 23) ORDER BY listing_date;

-- 9. Sponsored versus other postings
SELECT sponsored, COUNT(*) AS jobs FROM dbo.postings GROUP BY sponsored;

-- 10. Application types
SELECT application_type, COUNT(*) AS jobs FROM dbo.postings GROUP BY application_type ORDER BY jobs DESC;
