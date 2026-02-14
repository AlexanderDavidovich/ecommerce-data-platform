import psycopg2
import pandas as pd
from loguru import logger
from etl.config import SOURCE_CONN, TABLES_TO_EXTRACT


def get_connection(conn_params: dict):
    return psycopg2.connect(**conn_params)


def extract_table(table_name: str) -> pd.DataFrame:
    logger.info(f"Extracting: {table_name}")
    conn = get_connection(SOURCE_CONN)
    try:
        df = pd.read_sql(f"SELECT * FROM {table_name}", conn)
        logger.info(f"Extracted {len(df)} rows from {table_name}")
        return df
    finally:
        conn.close()


def extract_all() -> dict[str, pd.DataFrame]:
    data = {}
    for table in TABLES_TO_EXTRACT:
        data[table] = extract_table(table)
    return data
