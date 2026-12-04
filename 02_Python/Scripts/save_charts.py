from pathlib import Path
import pandas as pd
import matplotlib.pyplot as plt

root = Path(__file__).resolve().parents[2]
processed = root / '01_Data/Processed'
output = root / '02_Python/Visualizations'

output.mkdir(exist_ok=True)

postings = pd.read_csv(processed / 'postings.csv', usecols=[
    'formatted_work_type', 'location', 'title',
    'formatted_experience_level', 'annual_salary_usd'
])
job_skills = pd.read_csv(processed / 'job_skills.csv')
skills = pd.read_csv(processed / 'skills.csv')
job_industries = pd.read_csv(processed / 'job_industries.csv')
industries = pd.read_csv(processed / 'industries.csv')

work_types = postings['formatted_work_type'].value_counts()
locations = postings['location'].value_counts().head(10)
titles = postings['title'].value_counts().head(10)
salary = postings.groupby('formatted_experience_level')['annual_salary_usd'].median().sort_values()

job_skill_names = job_skills.merge(skills, on='skill_abr')
skill_counts = job_skill_names.groupby('skill_name')['job_id'].nunique().nlargest(10)

job_industry_names = job_industries.merge(industries, on='industry_id')
industry_counts = job_industry_names.groupby('industry_name')['job_id'].nunique().nlargest(10)

charts = [
    (work_types, 'Work types', 'work_types', 'Job postings'),
    (locations, 'Top locations', 'top_locations', 'Job postings'),
    (titles, 'Top job titles', 'top_job_titles', 'Job postings'),
    (salary, 'Median annual salary by experience', 'salary_by_experience', 'USD per year'),
    (skill_counts, 'Top skill categories', 'top_skills', 'Distinct job postings'),
    (industry_counts, 'Top industries', 'top_industries', 'Distinct job postings')
]

for values, title, filename, xlabel in charts:
    ax = values.sort_values().plot.barh(figsize=(9, 5), title=title)
    ax.set_xlabel(xlabel)
    plt.tight_layout()
    plt.savefig(output / f'{filename}.svg')
    plt.close()
