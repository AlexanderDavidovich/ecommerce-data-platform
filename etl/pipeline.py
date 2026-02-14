from loguru import logger
from etl.extract import extract_all
from etl.load import load_all
import time


def run():
    start = time.time()
    logger.info("ETL pipeline started")

    logger.info("Step 1/2: Extract from source (Olist PostgreSQL)")
    data = extract_all()

    logger.info("Step 2/2: Load into DWH staging (GreenPlum)")
    load_all(data)

    elapsed = round(time.time() - start, 2)
    logger.info(f"ETL pipeline finished in {elapsed}s")
    for table, df in data.items():
        logger.info(f"  {table}: {len(df)} rows")


if __name__ == "__main__":
    run()
