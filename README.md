# NBP Financial Data Pipeline

## Project Overview

An automated financial data pipeline designed to collect, transform,
validate and store historical exchange rate data from the National
Bank of Poland (NBP) REST API.

The project focuses on building an end-to-end ETL process using Python
and PostgreSQL, including automated data ingestion, relational database
design, SQL-based analytics, data quality validation and process monitoring.

The pipeline processes historical EUR and USD exchange rates against PLN.

## Technology Stack

- Python
- PostgreSQL
- SQL
- pandas
- SQLAlchemy
- psycopg2
- REST API
- JSON
- Bash
- macOS launchd
- pg_cron
- Git

## Data Source

National Bank of Poland (NBP) REST API

https://api.nbp.pl/

- Exchange rate table: A
- Currencies: EUR and USD
- Base currency: PLN
- Data format: JSON

## Pipeline Architecture

```mermaid
flowchart TD
    A[NBP REST API] --> B[Extract]
    B --> C[Transform]
    C --> D[Load]
    D --> E[(PostgreSQL)]
    F[macOS launchd] --> B
    G[pg_cron] --> H[Daily SQL Processing]
    E --> H
    H --> I[Data Quality Validation]
    I -->|Success| J[Materialized View Refresh]
    I -->|Failure| K[Process Logs]
    J --> K
    E --> L[SQL Analytics]
```

## ETL Process

### Extract

- Retrieve historical exchange rate data from the NBP REST API.
- Process JSON responses.
- Extract EUR and USD exchange rates.

### Transform

- Normalize the incoming data structure.
- Standardize column names and data types.
- Prepare records for relational database storage.

### Load

- Load transformed data into PostgreSQL using SQLAlchemy.
- Use database transactions.
- Prevent duplicate records using a composite primary key
  and ON CONFLICT DO NOTHING.

## Database Design

| Database Object | Purpose |
|---|---|
| currencies | Currency reference data |
| exchange_rates | Historical exchange rates |
| etl_logs | SQL processing and validation logs |
| monthly_exchange_summary | Monthly exchange rate statistics |
| monthly_rates_mv | Materialized monthly reporting view |

The database implements:

- Primary and foreign keys
- Composite primary key
- Relational data integrity
- Database indexes
- Views and materialized views
- Stored procedures
- Transactional data loading

## SQL Analytics

The analytical queries support:

- Historical exchange rate analysis
- Currency data enrichment
- Historical data coverage analysis
- Missing currency data identification
- Monthly exchange rate reporting
- EUR and USD exchange rate comparison
- Historical average comparison
- Percentage change analysis

SQL techniques include joins, aggregations, common table
expressions (CTEs) and window functions.

## Data Quality and Monitoring

The SQL processing layer validates:

- Availability of exchange rate records
- Non-positive exchange rates
- Invalid future exchange dates

Monitoring queries provide:

- Processing execution history
- Failed execution details
- Processing status summaries
- Data freshness indicators
- Scheduled job execution history

## Automation

| Process | Scheduler | Scheduled Time |
|---|---|---|
| Python ETL pipeline | macOS launchd | 14:00 |
| SQL processing | pg_cron | 14:15 |

The Python pipeline retrieves and loads exchange rate data.

The SQL processing job performs data quality validation,
refreshes the materialized view after successful validation
and records processing results.

The two schedules operate independently. The SQL job does not
explicitly wait for successful completion of the Python pipeline.

## Project Structure

```text
nbp-financial-data-pipeline/
├── etl/
│   ├── extract.py
│   ├── transform.py
│   └── load.py
├── sql/
│   ├── 01_create_tables.sql
│   ├── 02_seed_data.sql
│   ├── 03_create_indexes.sql
│   ├── 04_create_views.sql
│   ├── 05_create_procedures.sql
│   ├── 06_create_jobs.sql
│   ├── 07_analytical_queries.sql
│   └── 08_monitoring_queries.sql
├── scheduler/
│   └── com.nbp.etl.plist.example
├── main.py
├── run_etl.sh
├── requirements.txt
├── .gitignore
└── README.md
```

## Installation and Configuration

### 1. Create a Python virtual environment

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

### 2. Configure PostgreSQL

Create a PostgreSQL database named `nbp_financial`.

Execute SQL scripts 01 through 05 in numerical order
within the newly created database.

### 3. Configure database credentials

The default database configuration is:

- Host: localhost
- Port: 5432
- Database: nbp_financial
- User: postgres

Provide the database password through the DB_PASSWORD
environment variable.

For automated execution, run_etl.sh reads the password
from the following local file:

```text
~/.config/nbp-etl/db_password
```

Restrict access to the password file:

```bash
chmod 600 ~/.config/nbp-etl/db_password
```

Database passwords must not be committed to the repository.

### 4. Run the ETL pipeline

```bash
python main.py
```

### 5. Run SQL processing

```sql
CALL public.run_daily_processing();
```

### 6. Configure automated execution

For macOS scheduling, use the provided launchd configuration
template and replace the placeholder paths with local paths.

For automated PostgreSQL processing, install and configure
pg_cron, then execute 06_create_jobs.sql.

Verify the scheduler time zones before enabling both schedules.

### 7. Explore the results

Use the analytical and monitoring queries provided in:

- 07_analytical_queries.sql
- 08_monitoring_queries.sql

## Future Improvements

- Dependency-based workflow orchestration
- Automated testing
- Retry and error handling mechanisms
- Extended currency coverage
- Containerized deployment
- Data visualization dashboard
