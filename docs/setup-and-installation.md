# Setup and Run Notes

## Local prerequisites
- Java installed and available through `JAVA_HOME`
- Apache Kafka extracted under `D:\data-engineering\kafka_2.13-4.4.0`
- PostgreSQL running locally
- Python virtual environment at `D:\data-engineering\kafka-env`

## Python packages
```powershell
python -m pip install confluent-kafka "psycopg[binary]"
```

## Start Kafka
```powershell
cd "D:\data-engineering\kafka_2.13-4.4.0"
.\bin\windows\kafka-server-start.bat .\config\server.properties
```

Keep the broker terminal open while producing or consuming messages.

## Database
Database: `ecommerce_streaming`

Schemas: `raw`, `stg`, `analytics`

See the numbered SQL scripts in `../sql/`. Run schema/table creation scripts before transformation and loading scripts.
