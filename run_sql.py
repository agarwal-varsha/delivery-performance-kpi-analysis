"""Run a .sql file against olist.db, print every result, and save each result to outputs/.

Usage:  python run_sql.py sql/03_kpis.sql
"""
import sqlite3
import sys
from pathlib import Path
import pandas as pd

sql_file = Path(sys.argv[1])
con = sqlite3.connect('olist.db')
Path('outputs').mkdir(exist_ok=True)

result_number = 0
for statement in sql_file.read_text().split(';'):
    lines = [line for line in statement.strip().splitlines()]
    code = '\n'.join(line for line in lines if not line.strip().startswith('--')).strip()
    if not code:
        continue
    comments = [line.strip('- ').strip() for line in lines if line.strip().startswith('--')]
    title = comments[-1] if comments else ''
    if code.upper().startswith(('SELECT', 'WITH')):
        result_number += 1
        df = pd.read_sql(code, con)
        print(f'\n=== {title or "Result"} ===')
        print(df.to_string(index=False))
        df.to_csv(f'outputs/{sql_file.stem}_{result_number}.csv', index=False)
    else:
        con.execute(code)
        con.commit()

if sql_file.stem.startswith('02'):
    # Export the clean table for the Excel cross-check
    pd.read_sql('SELECT * FROM delivered_orders', con).to_csv('outputs/delivered_orders.csv', index=False)
    print('\nSaved outputs/delivered_orders.csv')
con.close()
