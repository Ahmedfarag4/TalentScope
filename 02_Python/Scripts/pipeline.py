"""TalentScope reproducible analysis. Run from project root or any directory."""
from pathlib import Path
import pandas as pd
import numpy as np
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from scipy.stats import kruskal
ROOT = Path(__file__).resolve().parents[2]
RAW = ROOT/'01_Data/Raw'
OUT = ROOT/'01_Data/Processed'
REPORT = ROOT/'05_Documentation/Reports'
FIG = ROOT/'02_Python/Visualizations'
TABLES = {'postings','companies','company_industries','company_specialities','employee_counts','benefits','job_industries','job_skills','salaries','industries','skills'}
KEYS = {'postings':['job_id'],'companies':['company_id'],'salaries':['salary_id'],'industries':['industry_id'],'skills':['skill_abr']}

def load():
    paths = {p.stem:p for p in RAW.rglob('*.csv')}
    assert TABLES <= paths.keys(), f'Missing: {TABLES-paths.keys()}'
    return {n:pd.read_csv(paths[n], dtype={'zip_code':'string','fips':'string'}, low_memory=False) for n in sorted(TABLES)}

def profile(t):
    return pd.DataFrame([{'table':n,'column':c,'dtype':str(d[c].dtype),'rows':len(d),'missing':int(d[c].isna().sum()),'distinct':d[c].nunique()} for n,d in t.items() for c in d])

def clean(t):
    result={}; audit=[]; rejects={}
    for n,raw in t.items():
        d=raw.copy()
        for c in d.select_dtypes(include=['object','string']):
            d[c]=d[c].str.strip().replace('',pd.NA)
        d=d.drop_duplicates().copy()
        if n in KEYS:
            assert not d[KEYS[n]].isna().any().any() and not d.duplicated(KEYS[n]).any(), n
        for c in ['job_id','company_id','salary_id','industry_id']:
            if c in d: d[c]=d[c].astype('Int64')
        result[n]=d
        audit.append({'table':n,'raw_rows':len(raw),'after_dedup':len(d)})
    for n,d in result.items():
        mask=pd.Series(False,index=d.index)
        for c,parent in [('job_id','postings'),('company_id','companies'),('industry_id','industries'),('skill_abr','skills')]:
            if c in d and n!=parent and not (n=='postings' and c=='company_id'):
                mask |= ~d[c].isin(result[parent][c])
        rejects[n]=d.loc[mask].copy()
        result[n]=d.loc[~mask].copy()
    p=result['postings']; p['company_id_source']=p['company_id']; p['company_id']=p['company_id'].where(p['company_id'].isin(result['companies']['company_id']))
    for a in audit:
        n=a['table'];a['orphan_rows']=len(rejects[n]);a['clean_rows']=len(result[n]); assert a['after_dedup']==a['orphan_rows']+a['clean_rows']
    return result,pd.DataFrame(audit),rejects

def features(t):
    factors={'YEARLY':1,'MONTHLY':12,'WEEKLY':52,'BIWEEKLY':26,'HOURLY':2080}
    for n in ['postings','salaries']:
        d=t[n]; lo=d.min_salary; hi=d.max_salary; med=d.med_salary
        valid_range=lo.gt(0)&hi.ge(lo)
        base=med.where(med.gt(0)).fillna(((lo+hi)/2).where(valid_range))
        d['annual_salary_estimate']=base*d.pay_period.map(factors)
        d['salary_basis']=np.select([med.gt(0),valid_range],['reported_median','range_midpoint'],default='unavailable')
        d['annual_salary_usd']=d.annual_salary_estimate.where(d.currency.eq('USD')&d.compensation_type.eq('BASE_SALARY'))
    p=t['postings']
    for c in ['listed_time','original_listed_time','expiry','closed_time']:
        p[c+'_utc']=pd.to_datetime(p[c],unit='ms',utc=True,errors='coerce')
    t['employee_counts']['time_recorded_utc']=pd.to_datetime(t['employee_counts'].time_recorded,unit='s',utc=True,errors='coerce')
    p['remote_status']=np.select([p.remote_allowed.eq(1),p.remote_allowed.eq(0)],['Remote allowed','Not remote'],default='Unknown')
    p['apply_view_ratio']=(p.applies/p.views).where(p.views.gt(0)&p.applies.ge(0)&p.applies.le(p.views))
    p['salary_available']=p.annual_salary_usd.notna()
    return t

def analyze(t):
    p=t['postings']; s=p.annual_salary_usd.dropna(); summary={'jobs':len(p),'companies_in_dimension':len(t['companies']),'linked_companies':p.company_id.nunique(),'usd_salary_observations':len(s),'median_annual_usd':s.median(),'remote_confirmed':int(p.remote_allowed.eq(1).sum()),'remote_unknown':int(p.remote_allowed.isna().sum()),'listed_from':str(p.listed_time_utc.min()),'listed_to':str(p.listed_time_utc.max())}
    metrics=pd.DataFrame(summary.items(),columns=['metric','value'])
    skills=t['job_skills'].merge(t['skills'],on='skill_abr',validate='many_to_one').groupby('skill_name').job_id.nunique().sort_values(ascending=False)
    industry=t['job_industries'].merge(t['industries'],on='industry_id',validate='many_to_one').groupby('industry_name',dropna=False).job_id.nunique().sort_values(ascending=False)
    experience=p.groupby('formatted_experience_level',dropna=False).agg(jobs=('job_id','size'),salary_n=('annual_salary_usd','count'),median_usd=('annual_salary_usd','median'))
    outputs={'kpis':metrics,'skills_demand':skills.rename('jobs').reset_index(),'industry_demand':industry.rename('jobs').reset_index(),'experience':experience.reset_index(),'location':p.location.value_counts().rename_axis('location').reset_index(name='jobs'),'work_type':p.formatted_work_type.value_counts(dropna=False).rename_axis('work_type').reset_index(name='jobs'),'company_demand':p.groupby('company_id').job_id.nunique().sort_values(ascending=False).rename('jobs').reset_index().merge(t['companies'][['company_id','name']],on='company_id',validate='one_to_one'),'daily_demand':p.groupby(p.listed_time_utc.dt.date).job_id.nunique().rename('jobs').reset_index(),'benefits_demand':t['benefits'].groupby(['type','inferred']).job_id.nunique().rename('jobs').reset_index()}
    for name,series in [('skills',skills),('industries',industry),('locations',p.location.value_counts()),('work_type',p.formatted_work_type.value_counts())]:
        fig,ax=plt.subplots(figsize=(9,5));series.head(10).sort_values().plot.barh(ax=ax);ax.set_title('Top '+name+' by distinct job postings');ax.set_xlabel('Job postings');fig.tight_layout();fig.savefig(FIG/f'{name}.png',dpi=150);plt.close(fig)
    fig,ax=plt.subplots(figsize=(9,5));s[s<=s.quantile(.99)].plot.hist(bins=45,ax=ax);ax.set_title('Annual USD salary estimates (up to 99th percentile; display only)');ax.set_xlabel('USD/year');fig.tight_layout();fig.savefig(FIG/'salary_distribution.png',dpi=150);plt.close(fig)
    groups={str(k):g.annual_salary_usd.dropna().to_numpy() for k,g in p.groupby('formatted_experience_level') if g.annual_salary_usd.count()>=30}
    stat,pval=kruskal(*groups.values()) if len(groups)>=2 else (np.nan,np.nan)
    outputs['statistical_analysis']=pd.DataFrame([{'test':'Kruskal-Wallis','groups':'; '.join(f'{k}: {len(v)}' for k,v in groups.items()),'statistic':stat,'p_value':pval,'limitation':'Unadjusted observational comparison; salary disclosure selection; not causal or representative.'}])
    return outputs

def export(t, rejects):
    for n,d in t.items():
        d.to_csv(OUT/f'{n}.csv',index=False)
        r=pd.read_csv(OUT/f'{n}.csv',usecols=[d.columns[0]])
        assert len(r)==len(d),n
    for n,d in rejects.items():
        if len(d): d.to_csv(OUT/'quarantine'/f'{n}.csv',index=False)

def main():
    for p in [OUT,REPORT,FIG,OUT/'quarantine']:p.mkdir(parents=True,exist_ok=True)
    t=load();profile(t).to_csv(REPORT/'raw_profile.csv',index=False)
    t,audit,rejects=clean(t);audit.to_csv(REPORT/'cleaning_audit.csv',index=False)
    t=features(t);profile(t).to_csv(REPORT/'processed_profile.csv',index=False)
    for n,d in analyze(t).items():d.to_csv(REPORT/f'{n}.csv',index=False)
    export(t,rejects);print(audit.to_string(index=False));print('PASS: key uniqueness, row reconciliation, export row counts')
if __name__=='__main__':main()
