"""
load_raw_data.py
----------------
Loads synthetic raw data CSVs into DuckDB since dbt seed has a 
known compatibility issue with dbt-core 1.10.x + Python 3.10.
All data is completely synthetic and created for learning purposes.
"""

import duckdb
import os

DB_PATH = os.path.join(os.path.dirname(__file__), 'local.duckdb')

tables = {
    'raw_customers': 'seeds/raw_customers.csv',
    'raw_orders':    'seeds/raw_orders.csv',
    'raw_products':  'seeds/raw_products.csv',
    'raw_events':    'seeds/raw_events.csv',
}

conn = duckdb.connect(DB_PATH)

for table_name, csv_path in tables.items():
    conn.execute(f"""
        CREATE OR REPLACE TABLE main.{table_name} AS
        SELECT * FROM read_csv_auto('{csv_path}', header=true)
    """)
    count = conn.execute(f"SELECT COUNT(*) FROM main.{table_name}").fetchone()[0]
    print(f"✅ {table_name}: {count} rows loaded")

conn.close()
print("\n🚀 All tables loaded! Run 'dbt run' to build the pipeline.")