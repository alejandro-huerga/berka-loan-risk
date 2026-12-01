import sqlite3
import pandas as pd
from sqlalchemy import create_engine

# Conexión al servidor público (credenciales de invitado)
servidor = create_engine(
    "mysql+pymysql://guest:ctu-relational@relational.fel.cvut.cz:3306/financial"
)

# Archivo local donde se guardará todo
local = sqlite3.connect("berka.db")

# Pedimos al servidor la lista de tablas y copiamos cada una
tablas = pd.read_sql("SHOW TABLES", servidor).iloc[:, 0].tolist()

for t in tablas:
    df = pd.read_sql(f"SELECT * FROM `{t}`", servidor)
    df.to_sql(t, local, if_exists="replace", index=False)
    print(f"{t}: {len(df)} filas")

local.close()
print("Listo: berka.db creado")



