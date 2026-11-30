"""Verify exported tables and run all notebooks in fresh kernels."""
from pathlib import Path
import json
import pandas as pd
import nbformat
from nbclient import NotebookClient
import pipeline as pl

def verify_exports():
    tables = {n: pd.read_csv(pl.OUT / f'{n}.csv', low_memory=False) for n in pl.TABLES}
    audit = pd.read_csv(pl.REPORT / 'cleaning_audit.csv').set_index('table')
    for n, d in tables.items():
        assert len(d) == audit.loc[n, 'clean_rows'], n
        assert not d.duplicated().any(), n
        if n in pl.KEYS:
            keys = pl.KEYS[n]
            assert not d[keys].isna().any().any() and not d.duplicated(keys).any(), n
        for c, parent in [('job_id','postings'),('company_id','companies'),('industry_id','industries'),('skill_abr','skills')]:
            if c in d and n != parent:
                values = d[c].dropna() if n == 'postings' and c == 'company_id' else d[c]
                assert values.isin(tables[parent][c]).all(), (n,c)
    p = tables['postings']
    assert p.remote_allowed.isna().equals(p.remote_status.eq('Unknown'))
    assert p.loc[p.annual_salary_usd.notna(), 'currency'].eq('USD').all()
    assert p.loc[p.annual_salary_usd.notna(), 'compensation_type'].eq('BASE_SALARY').all()
    assert p.annual_salary_usd.dropna().gt(0).all()
    assert p.apply_view_ratio.dropna().between(0,1).all()
    assert len(p) == audit.loc['postings','raw_rows']
    print('PASS: 11 exported tables, primary keys, foreign keys, duplicates, row counts and feature rules', flush=True)

def main():
    verify_exports()
    results = []
    for path in sorted((pl.ROOT/'02_Python/Notebooks').glob('*.ipynb')):
        nb = nbformat.read(path, as_version=4)
        nbformat.validate(nb)
        NotebookClient(nb, timeout=600, kernel_name='python3', resources={'metadata': {'path': str(path.parent)}}).execute()
        results.append({'notebook': path.name, 'status': 'PASS'})
        print(path.name, 'PASS', flush=True)
    verify_exports()
    (pl.REPORT/'verification.json').write_text(json.dumps({'export_checks':'PASS','notebooks':results}, indent=2), encoding='utf-8')

if __name__ == '__main__':
    main()
