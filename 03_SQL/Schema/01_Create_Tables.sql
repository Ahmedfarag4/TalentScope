IF DB_ID('TalentScope') IS NULL
    CREATE DATABASE TalentScope;
GO
USE TalentScope;
GO

IF OBJECT_ID('dbo.companies', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.companies (
        company_id bigint NOT NULL,
        name nvarchar(255),
        description nvarchar(max),
        company_size float,
        state nvarchar(100),
        country nvarchar(100),
        city nvarchar(255),
        zip_code nvarchar(50),
        address nvarchar(max),
        url nvarchar(max)
    );
END;
GO

IF OBJECT_ID('dbo.industries', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.industries (
        industry_id bigint NOT NULL,
        industry_name nvarchar(255)
    );
END;
GO

IF OBJECT_ID('dbo.skills', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.skills (
        skill_abr nvarchar(50) NOT NULL,
        skill_name nvarchar(255)
    );
END;
GO

IF OBJECT_ID('dbo.postings', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.postings (
        job_id bigint NOT NULL,
        company_name nvarchar(max),
        title nvarchar(max),
        description nvarchar(max),
        max_salary float,
        pay_period nvarchar(50),
        location nvarchar(max),
        company_id bigint NULL,
        views float,
        med_salary float,
        min_salary float,
        formatted_work_type nvarchar(100),
        applies float,
        original_listed_time float,
        remote_allowed float,
        job_posting_url nvarchar(max),
        application_url nvarchar(max),
        application_type nvarchar(100),
        expiry float,
        closed_time float,
        formatted_experience_level nvarchar(100),
        skills_desc nvarchar(max),
        listed_time float,
        posting_domain nvarchar(max),
        sponsored float,
        work_type nvarchar(100),
        currency nvarchar(20),
        compensation_type nvarchar(100),
        normalized_salary float,
        zip_code nvarchar(100),
        fips nvarchar(100),
        annual_salary float,
        annual_salary_usd float,
        listed_time_utc nvarchar(50),
        original_listed_time_utc nvarchar(50),
        expiry_utc nvarchar(50),
        closed_time_utc nvarchar(50),
        remote_status nvarchar(50)
    );
END;
GO

IF OBJECT_ID('dbo.company_industries', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.company_industries (
        company_id bigint NOT NULL,
        industry nvarchar(max)
    );
END;
GO

IF OBJECT_ID('dbo.company_specialities', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.company_specialities (
        company_id bigint NOT NULL,
        speciality nvarchar(max)
    );
END;
GO

IF OBJECT_ID('dbo.employee_counts', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.employee_counts (
        company_id bigint NOT NULL,
        employee_count float,
        follower_count float,
        time_recorded float
    );
END;
GO

IF OBJECT_ID('dbo.benefits', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.benefits (
        job_id bigint NOT NULL,
        inferred float,
        [type] nvarchar(max)
    );
END;
GO

IF OBJECT_ID('dbo.job_industries', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.job_industries (
        job_id bigint NOT NULL,
        industry_id bigint NOT NULL
    );
END;
GO

IF OBJECT_ID('dbo.job_skills', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.job_skills (
        job_id bigint NOT NULL,
        skill_abr nvarchar(50) NOT NULL
    );
END;
GO

IF OBJECT_ID('dbo.salaries', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.salaries (
        salary_id bigint NOT NULL,
        job_id bigint NOT NULL,
        max_salary float,
        med_salary float,
        min_salary float,
        pay_period nvarchar(50),
        currency nvarchar(20),
        compensation_type nvarchar(100),
        annual_salary float,
        annual_salary_usd float
    );
END;
GO
