USE TalentScope;
GO
-- SQL Server 2017+; service account must be able to read this folder.
-- Existing nonempty tables are skipped. Review row counts before continuing.
SET XACT_ABORT ON;
BEGIN TRY
    BEGIN TRANSACTION;
    IF NOT EXISTS (SELECT 1 FROM dbo.companies)
    BEGIN
        BULK INSERT dbo.companies
        FROM 'E:\TalentScope\01_Data\Processed\companies.csv'
        WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ',', FIELDQUOTE = '"', CODEPAGE = '65001', ROWTERMINATOR = '\n', KEEPNULLS, MAXERRORS = 0);
    END;

    IF NOT EXISTS (SELECT 1 FROM dbo.industries)
    BEGIN
        BULK INSERT dbo.industries
        FROM 'E:\TalentScope\01_Data\Processed\industries.csv'
        WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ',', FIELDQUOTE = '"', CODEPAGE = '65001', ROWTERMINATOR = '\n', KEEPNULLS, MAXERRORS = 0);
    END;

    IF NOT EXISTS (SELECT 1 FROM dbo.skills)
    BEGIN
        BULK INSERT dbo.skills
        FROM 'E:\TalentScope\01_Data\Processed\skills.csv'
        WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ',', FIELDQUOTE = '"', CODEPAGE = '65001', ROWTERMINATOR = '\n', KEEPNULLS, MAXERRORS = 0);
    END;

    IF NOT EXISTS (SELECT 1 FROM dbo.postings)
    BEGIN
        BULK INSERT dbo.postings
        FROM 'E:\TalentScope\01_Data\Processed\postings.csv'
        WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ',', FIELDQUOTE = '"', CODEPAGE = '65001', ROWTERMINATOR = '\n', KEEPNULLS, MAXERRORS = 0);
    END;

    IF NOT EXISTS (SELECT 1 FROM dbo.company_industries)
    BEGIN
        BULK INSERT dbo.company_industries
        FROM 'E:\TalentScope\01_Data\Processed\company_industries.csv'
        WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ',', FIELDQUOTE = '"', CODEPAGE = '65001', ROWTERMINATOR = '\n', KEEPNULLS, MAXERRORS = 0);
    END;

    IF NOT EXISTS (SELECT 1 FROM dbo.company_specialities)
    BEGIN
        BULK INSERT dbo.company_specialities
        FROM 'E:\TalentScope\01_Data\Processed\company_specialities.csv'
        WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ',', FIELDQUOTE = '"', CODEPAGE = '65001', ROWTERMINATOR = '\n', KEEPNULLS, MAXERRORS = 0);
    END;

    IF NOT EXISTS (SELECT 1 FROM dbo.employee_counts)
    BEGIN
        BULK INSERT dbo.employee_counts
        FROM 'E:\TalentScope\01_Data\Processed\employee_counts.csv'
        WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ',', FIELDQUOTE = '"', CODEPAGE = '65001', ROWTERMINATOR = '\n', KEEPNULLS, MAXERRORS = 0);
    END;

    IF NOT EXISTS (SELECT 1 FROM dbo.benefits)
    BEGIN
        BULK INSERT dbo.benefits
        FROM 'E:\TalentScope\01_Data\Processed\benefits.csv'
        WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ',', FIELDQUOTE = '"', CODEPAGE = '65001', ROWTERMINATOR = '\n', KEEPNULLS, MAXERRORS = 0);
    END;

    IF NOT EXISTS (SELECT 1 FROM dbo.job_industries)
    BEGIN
        BULK INSERT dbo.job_industries
        FROM 'E:\TalentScope\01_Data\Processed\job_industries.csv'
        WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ',', FIELDQUOTE = '"', CODEPAGE = '65001', ROWTERMINATOR = '\n', KEEPNULLS, MAXERRORS = 0);
    END;

    IF NOT EXISTS (SELECT 1 FROM dbo.job_skills)
    BEGIN
        BULK INSERT dbo.job_skills
        FROM 'E:\TalentScope\01_Data\Processed\job_skills.csv'
        WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ',', FIELDQUOTE = '"', CODEPAGE = '65001', ROWTERMINATOR = '\n', KEEPNULLS, MAXERRORS = 0);
    END;

    IF NOT EXISTS (SELECT 1 FROM dbo.salaries)
    BEGIN
        BULK INSERT dbo.salaries
        FROM 'E:\TalentScope\01_Data\Processed\salaries.csv'
        WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ',', FIELDQUOTE = '"', CODEPAGE = '65001', ROWTERMINATOR = '\n', KEEPNULLS, MAXERRORS = 0);
    END;
    COMMIT;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    THROW;
END CATCH;
GO
