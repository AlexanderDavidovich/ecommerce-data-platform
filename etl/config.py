import os
from dotenv import load_dotenv

load_dotenv()

SOURCE_CONN = {
    "host": os.getenv("SOURCE_HOST", "localhost"),
    "port": int(os.getenv("SOURCE_PORT", 5432)),
    "dbname": os.getenv("SOURCE_DB", "olist"),
    "user": os.getenv("SOURCE_USER", "analyst"),
    "password": os.getenv("SOURCE_PASSWORD", "analyst123"),
}

DWH_CONN = {
    "host": os.getenv("DWH_HOST", "localhost"),
    "port": int(os.getenv("DWH_PORT", 5433)),
    "dbname": os.getenv("DWH_DB", "dwh"),
    "user": os.getenv("DWH_USER", "gpadmin"),
    "password": os.getenv("DWH_PASSWORD", "gpadmin"),
}

TABLES_TO_EXTRACT = [
    "orders",
    "customers",
    "order_items",
    "products",
    "category_translation",
    "order_payments",
    "order_reviews",
]
