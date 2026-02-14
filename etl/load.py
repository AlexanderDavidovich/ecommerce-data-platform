import psycopg2
import pandas as pd
from sqlalchemy import create_engine
from loguru import logger
from etl.config import DWH_CONN


def get_dwh_engine():
    c = DWH_CONN
    url = f"postgresql+psycopg2://{c['user']}:{c['password']}@{c['host']}:{c['port']}/{c['dbname']}"
    return create_engine(url)


def load_to_staging(df: pd.DataFrame, table_name: str, schema: str = "staging"):
    engine = get_dwh_engine()
    target = f"{schema}.{table_name}"
    logger.info(f"Loading {len(df)} rows into {target}")
    df.to_sql(
        name=table_name,
        con=engine,
        schema=schema,
        if_exists="replace",
        index=False,
        chunksize=10_000,
        method="multi",
    )
    logger.info(f"Loaded {target}")


def load_all(data: dict[str, pd.DataFrame]):
    conn = psycopg2.connect(**DWH_CONN)
    conn.autocommit = True
    with conn.cursor() as cur:
        cur.execute("CREATE SCHEMA IF NOT EXISTS staging;")
    conn.close()

    for table_name, df in data.items():
        load_to_staging(df, table_name)
