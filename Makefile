DATA_PATH ?= D:\docker-data\ecommerce-platform

dirs:
	mkdir -p $(DATA_PATH)\source
	mkdir -p $(DATA_PATH)\greenplum

up:
	docker-compose up -d

down:
	docker-compose down

etl:
	python -m etl.pipeline

dbt-run:
	cd dbt && dbt run --profiles-dir .

dbt-test:
	cd dbt && dbt test --profiles-dir .

dbt-docs:
	cd dbt && dbt docs generate --profiles-dir . && dbt docs serve --profiles-dir .

all: up etl dbt-run dbt-test
