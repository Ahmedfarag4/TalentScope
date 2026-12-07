# TalentScope relationships

```mermaid
erDiagram
    COMPANIES o|--o{ POSTINGS : "company_id (nullable in postings)"
    COMPANIES ||--o{ COMPANY_INDUSTRIES : company_id
    COMPANIES ||--o{ COMPANY_SPECIALITIES : company_id
    COMPANIES ||--o{ EMPLOYEE_COUNTS : company_id
    POSTINGS ||--o{ BENEFITS : job_id
    POSTINGS ||--o{ SALARIES : job_id
    POSTINGS ||--o{ JOB_SKILLS : job_id
    SKILLS ||--o{ JOB_SKILLS : skill_abr
    POSTINGS ||--o{ JOB_INDUSTRIES : job_id
    INDUSTRIES ||--o{ JOB_INDUSTRIES : industry_id
```

The company relationship is optional for an individual posting. Each bridge row refers to a single parent. Primary keys: companies.company_id, postings.job_id, salaries.salary_id, industries.industry_id, skills.skill_abr. Bridge and snapshot tables retain their source rows without assuming an unverified composite key.
