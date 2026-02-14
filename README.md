# E-commerce Data Platform

ETL-пайплайн и аналитическое хранилище на основе датасета Olist Brazilian E-Commerce (100k заказов). Проект демонстрирует построение DWH с нуля: от сырых транзакционных данных до витрин данных в star schema через dbt.

---

## Архитектура

```
┌─────────────────────┐        ┌──────────────────────────────────────────┐
│   Source DB         │        │   DWH (GreenPlum / PostgreSQL)           │
│   PostgreSQL 16     │─ETL───▶│                                          │
│   db: olist         │        │   staging.*          marts.*             │
│   7 таблиц          │        │   ├── orders    ──▶  ├── dim_customers   │
│                     │        │   ├── customers       ├── dim_products   │
└─────────────────────┘        │   ├── order_items     ├── dim_dates      │
                                │   ├── products        └── fct_orders    │
                                │   ├── payments              ↑           │
                                │   ├── reviews          dbt models       │
                                │   └── categories                        │
                                └──────────────────────────────────────────┘
```

**Слои:**
- **staging** — сырые данные 1-в-1 из source, без трансформаций
- **marts** — star schema: 3 измерения + факт-таблица, построены через dbt

---

## Стек

| Компонент | Технология | Зачем |
|---|---|---|
| Контейнеризация | Docker Compose | изолированная среда, воспроизводимость |
| Source DB | PostgreSQL 16 | транзакционная база, имитация OLTP |
| DWH | GreenPlum (PostgreSQL-совместимый) | аналитическое хранилище, OLAP |
| ETL | Python, pandas, SQLAlchemy, psycopg2 | Extract → Load в staging |
| Трансформации | dbt | staging → marts, тесты качества данных |
| Логирование | loguru | отслеживание ETL-прогона |

---

## Модель данных

```
                    dim_dates (date_key)
                         │
dim_customers ────── fct_orders ────── dim_products
(customer_id)      (99 992 строк)      (product_id)
```

**fct_orders** содержит: `order_id`, ключи измерений, `order_status`, `payment_type`, `price`, `freight_value`, `payment_value`, `review_score`, `delivery_days`.

**GreenPlum-специфика** — в SQL-файлах закомментированы продакшн-директивы:
```sql
-- GreenPlum: DISTRIBUTED BY (order_id)   -- распределение по сегментам
-- GreenPlum: DISTRIBUTED REPLICATED      -- для справочников
```

---

## Результаты ETL

| Таблица | Строк загружено |
|---|---|
| orders | 99 441 |
| customers | 99 441 |
| order_items | 112 650 |
| products | 32 951 |
| order_payments | 103 886 |
| order_reviews | 99 224 |
| category_translation | 71 |
| **fct_orders (витрина)** | **99 992** |

ETL-прогон: ~52 секунды. dbt: 7/7 моделей ✅, 13/14 тестов ✅.

**Data quality finding:** 778 строк в `fct_orders` имеют `NULL price` — заказы без позиций в `order_items`. Это особенность исходных данных Olist, не баг пайплайна.

---

## Структура проекта

```
ecommerce-data-platform/
├── etl/
│   ├── config.py         # конфигурация подключений через .env
│   ├── extract.py        # извлечение из source DB
│   ├── load.py           # загрузка в GreenPlum staging
│   └── pipeline.py       # точка входа, оркестрация E→L
├── sql/
│   ├── staging/          # DDL staging-таблиц с GreenPlum-директивами
│   └── marts/            # DDL dimensions + fact table
├── dbt/
│   ├── models/
│   │   ├── staging/      # stg_* views — приведение типов, базовая фильтрация
│   │   └── marts/        # dim_* и fct_* tables — финальные витрины
│   ├── schema.yml        # тесты: not_null, unique
│   ├── dbt_project.yml
│   └── profiles.yml
├── docker-compose.yml
├── requirements.txt
├── Makefile
└── .env.example
```

---

## Быстрый старт

```bash
# 1. Конфигурация
cp .env.example .env
# Укажи DATA_PATH — диск где есть место (не C:)

# 2. Создать папки для volumes
mkdir E:\docker-data\ecommerce-platform\greenplum

# 3. Поднять контейнеры
docker-compose up -d

# 4. Зависимости
pip install -r requirements.txt

# 5. ETL: source → staging
python -m etl.pipeline

# 6. dbt: staging → marts
cd dbt
dbt run --profiles-dir .
dbt test --profiles-dir .
```

### Подключение к DWH

```
Host:     localhost
Port:     5433
Database: dwh
User:     gpadmin
Password: gpadmin
```

---

## Что планируется добавить

- Apache Airflow — оркестрация ETL по расписанию (DAG с retry-логикой)
- Great Expectations — формальные data quality checks
- Партиционирование `fct_orders` по месяцам (GreenPlum `PARTITION BY`)