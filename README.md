# SQL Data Warehouse Project

A runnable SQL Server starter warehouse demonstrating a simple sales ETL,
dimensional model, and analytical query. The data flow is:

`stg.Sales` (raw source) → `dw.DimCustomer`, `dw.DimProduct`, `dw.DimDate`,
and `dw.FactSales` (analytics-ready star schema).

## Requirements

- SQL Server 2017 or later
- SQL Server Management Studio (SSMS) or `sqlcmd`

## Run the project

Connect to the SQL Server instance with a login allowed to create a database,
then execute these scripts in order from the repository root:

1. `sql/01_create_database.sql` — creates and selects `SalesDataWarehouse`.
2. `sql/02_create_schema.sql` — creates staging and warehouse tables.
3. `sql/03_load_sample_data.sql` — loads the example source rows.
4. `sql/04_create_etl.sql` — creates and runs the ETL stored procedure.
5. `sql/05_analytics.sql` — reports monthly sales by product category.
6. `sql/tests/validate_warehouse.sql` — checks the sample load and ETL
   idempotency.

In SSMS, open and execute each script in the same SQL Server instance; each
script selects the warehouse database where necessary. With `sqlcmd`, run:

```sh
sqlcmd -S localhost -E -i sql/01_create_database.sql
sqlcmd -S localhost -E -i sql/02_create_schema.sql
sqlcmd -S localhost -E -i sql/03_load_sample_data.sql
sqlcmd -S localhost -E -i sql/04_create_etl.sql
sqlcmd -S localhost -E -i sql/05_analytics.sql
sqlcmd -S localhost -E -i sql/tests/validate_warehouse.sql
```

Replace `localhost` and `-E` with the server and authentication options for
your environment. The database script is safe to rerun; the sample loader
replaces its own sample staging rows, and the ETL procedure can be rerun
without duplicating facts.

## Model and ETL behavior

- `stg.Sales` stores source order lines.
- `dw.DimCustomer`, `dw.DimProduct`, and `dw.DimDate` hold descriptive
  dimensions; `dw.FactSales` stores one row per source order line.
- The stored procedure refreshes changed dimension attributes, ignores
  incomplete or invalid source rows, and inserts or updates fact rows in a
  transaction.
- The analytics script aggregates revenue and units by month and category.

The scripts use a compact synthetic sales dataset so the full workflow can be
run without external files or services.