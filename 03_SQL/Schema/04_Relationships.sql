USE TalentScope;
GO
-- Run only after checking counts and orphan records.
SET XACT_ABORT ON;
BEGIN TRY
    BEGIN TRANSACTION;
    IF NOT EXISTS (SELECT 1 FROM sys.key_constraints WHERE parent_object_id = OBJECT_ID('dbo.companies') AND type = 'PK')
        ALTER TABLE dbo.companies ADD CONSTRAINT PK_companies PRIMARY KEY (company_id);
    IF NOT EXISTS (SELECT 1 FROM sys.key_constraints WHERE parent_object_id = OBJECT_ID('dbo.industries') AND type = 'PK')
        ALTER TABLE dbo.industries ADD CONSTRAINT PK_industries PRIMARY KEY (industry_id);
    IF NOT EXISTS (SELECT 1 FROM sys.key_constraints WHERE parent_object_id = OBJECT_ID('dbo.skills') AND type = 'PK')
        ALTER TABLE dbo.skills ADD CONSTRAINT PK_skills PRIMARY KEY (skill_abr);
    IF NOT EXISTS (SELECT 1 FROM sys.key_constraints WHERE parent_object_id = OBJECT_ID('dbo.postings') AND type = 'PK')
        ALTER TABLE dbo.postings ADD CONSTRAINT PK_postings PRIMARY KEY (job_id);
    IF NOT EXISTS (SELECT 1 FROM sys.key_constraints WHERE parent_object_id = OBJECT_ID('dbo.salaries') AND type = 'PK')
        ALTER TABLE dbo.salaries ADD CONSTRAINT PK_salaries PRIMARY KEY (salary_id);
    IF OBJECT_ID('dbo.FK_postings_companies', 'F') IS NULL
        ALTER TABLE dbo.postings WITH CHECK ADD CONSTRAINT FK_postings_companies FOREIGN KEY (company_id) REFERENCES dbo.companies (company_id);
    IF OBJECT_ID('dbo.FK_company_industries_companies', 'F') IS NULL
        ALTER TABLE dbo.company_industries WITH CHECK ADD CONSTRAINT FK_company_industries_companies FOREIGN KEY (company_id) REFERENCES dbo.companies (company_id);
    IF OBJECT_ID('dbo.FK_company_specialities_companies', 'F') IS NULL
        ALTER TABLE dbo.company_specialities WITH CHECK ADD CONSTRAINT FK_company_specialities_companies FOREIGN KEY (company_id) REFERENCES dbo.companies (company_id);
    IF OBJECT_ID('dbo.FK_employee_counts_companies', 'F') IS NULL
        ALTER TABLE dbo.employee_counts WITH CHECK ADD CONSTRAINT FK_employee_counts_companies FOREIGN KEY (company_id) REFERENCES dbo.companies (company_id);
    IF OBJECT_ID('dbo.FK_benefits_postings', 'F') IS NULL
        ALTER TABLE dbo.benefits WITH CHECK ADD CONSTRAINT FK_benefits_postings FOREIGN KEY (job_id) REFERENCES dbo.postings (job_id);
    IF OBJECT_ID('dbo.FK_job_industries_postings', 'F') IS NULL
        ALTER TABLE dbo.job_industries WITH CHECK ADD CONSTRAINT FK_job_industries_postings FOREIGN KEY (job_id) REFERENCES dbo.postings (job_id);
    IF OBJECT_ID('dbo.FK_job_skills_postings', 'F') IS NULL
        ALTER TABLE dbo.job_skills WITH CHECK ADD CONSTRAINT FK_job_skills_postings FOREIGN KEY (job_id) REFERENCES dbo.postings (job_id);
    IF OBJECT_ID('dbo.FK_salaries_postings', 'F') IS NULL
        ALTER TABLE dbo.salaries WITH CHECK ADD CONSTRAINT FK_salaries_postings FOREIGN KEY (job_id) REFERENCES dbo.postings (job_id);
    IF OBJECT_ID('dbo.FK_job_industries_industries', 'F') IS NULL
        ALTER TABLE dbo.job_industries WITH CHECK ADD CONSTRAINT FK_job_industries_industries FOREIGN KEY (industry_id) REFERENCES dbo.industries (industry_id);
    IF OBJECT_ID('dbo.FK_job_skills_skills', 'F') IS NULL
        ALTER TABLE dbo.job_skills WITH CHECK ADD CONSTRAINT FK_job_skills_skills FOREIGN KEY (skill_abr) REFERENCES dbo.skills (skill_abr);
    COMMIT;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    THROW;
END CATCH;
GO
