
import sqlite3
from pathlib import Path

import pandas as pd
from sqlalchemy import create_engine


# Project paths
PROJECT_ROOT = Path(__file__).resolve().parents[1]
DATABASE_DIR = PROJECT_ROOT / "sql"
DATABASE_PATH = DATABASE_DIR / "berka.db"

# Create the database directory if it does not exist
DATABASE_DIR.mkdir(parents=True, exist_ok=True)

# Connect to the public CTU MySQL server
server = create_engine(
    "mysql+pymysql://guest:ctu-relational@relational.fel.cvut.cz:3306/financial"
)

# Create the local SQLite database
local = sqlite3.connect(DATABASE_PATH)

try:
    # Retrieve all available tables
    tables = pd.read_sql("SHOW TABLES", server).iloc[:, 0].tolist()

    # Copy each table into the local SQLite database
    for table in tables:
        df = pd.read_sql(f"SELECT * FROM `{table}`", server)
        df.to_sql(table, local, if_exists="replace", index=False)
        print(f"{table}: {len(df)} rows")

finally:
    local.close()
    server.dispose()

print(f"SQLite database created at: {DATABASE_PATH}")
