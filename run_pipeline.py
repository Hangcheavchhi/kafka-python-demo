
import logging
from pathlib import Path

import psycopg


# --------------------------------------------------
# 1. CONFIGURATION
# --------------------------------------------------

BASE_DIR = Path(__file__).resolve().parent
SQL_DIR = BASE_DIR / "sql"
LOG_DIR = BASE_DIR / "logs"

LOG_DIR.mkdir(exist_ok=True)

LOG_FILE = LOG_DIR / "pipeline.log"

DB_CONFIG = {
    "host": "localhost",
    "port": 5432,
    "dbname": "ecommerce_streaming",
    "user": "postgres",
}

SQL_FILES = [
    "14_validate_and_quarantine.sql",
    "10_incremental_raw_to_staging.sql",
    "11_incremental_load_dimensions.sql",
    "12_incremental_load_facts.sql",
]


# --------------------------------------------------
# 2. LOGGING
# --------------------------------------------------

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s | %(levelname)s | %(message)s",
    handlers=[
        logging.FileHandler(LOG_FILE, encoding="utf-8"),
    ],
)

logger = logging.getLogger(__name__)


# --------------------------------------------------
# 3. SQL EXECUTION
# --------------------------------------------------

def execute_sql_file(conn, filename):

    sql_path = SQL_DIR / filename

    if not sql_path.exists():
        raise FileNotFoundError(
            f"SQL file not found: {sql_path}"
        )

    sql = sql_path.read_text(encoding="utf-8")

    with conn.cursor() as cursor:
        cursor.execute(sql)
        affected_rows = cursor.rowcount

    logger.info(
        "%s completed | Rows affected: %s",
        filename,
        affected_rows,
    )

    return affected_rows


# --------------------------------------------------
# 4. PIPELINE VALIDATION
# --------------------------------------------------

def validate_pipeline(conn):

    query = """
        SELECT
            (SELECT COUNT(*) FROM raw.order_events),
            (SELECT COUNT(*) FROM stg.order_events_clean),
            (SELECT COUNT(*) FROM raw.quarantined_order_events),
            (SELECT COUNT(*) FROM analytics.dim_customers),
            (SELECT COUNT(*) FROM analytics.fact_orders);
    """

    with conn.cursor() as cursor:
        cursor.execute(query)

        (
            raw_count,
            staging_count,
            quarantine_count,
            customer_count,
            fact_count,
        ) = cursor.fetchone()

    logger.info("PIPELINE VALIDATION")
    logger.info("Raw orders: %s", raw_count)
    logger.info("Staging orders: %s", staging_count)
    logger.info("Quarantined orders: %s", quarantine_count)
    logger.info("Dimension customers: %s", customer_count)
    logger.info("Fact orders: %s", fact_count)

    if staging_count + quarantine_count > raw_count:
        raise ValueError(
            "Staging and quarantine counts exceed raw count."
        )

    if fact_count > staging_count:
        raise ValueError(
            "Fact table contains more orders than staging."
        )

    logger.info("Validation passed.")

    return {
        "raw_orders": raw_count,
        "staging_orders": staging_count,
        "quarantined_orders": quarantine_count,
        "customers": customer_count,
        "fact_orders": fact_count,
    }


# --------------------------------------------------
# 5. MAIN PIPELINE
# --------------------------------------------------

def main():

    logger.info("=" * 55)
    logger.info("STARTING E-COMMERCE ETL PIPELINE")
    logger.info("=" * 55)

    run_id = None

    try:

        # Autocommit allows us to record the run status
        # independently from the ETL transaction.
        with psycopg.connect(
            **DB_CONFIG,
            autocommit=True,
        ) as conn:

            # Create pipeline run record
            with conn.cursor() as cursor:
                cursor.execute(
                    """
                    INSERT INTO analytics.pipeline_runs (
                        pipeline_name,
                        status
                    )
                    VALUES (%s, 'running')
                    RETURNING run_id;
                    """,
                    ("ecommerce_etl",),
                )

                run_id = cursor.fetchone()[0]

            logger.info("Pipeline run ID: %s", run_id)

            try:

                # Execute all ETL steps atomically
                with conn.transaction():

                    for filename in SQL_FILES:
                        execute_sql_file(conn, filename)

                    results = validate_pipeline(conn)

                    with conn.cursor() as cursor:
                        cursor.execute(
                            """
                            UPDATE analytics.pipeline_runs
                            SET
                                finished_at = CURRENT_TIMESTAMP,
                                status = 'success',
                                raw_orders = %s,
                                staging_orders = %s,
                                quarantined_orders = %s,
                                dimension_customers = %s,
                                fact_orders = %s
                            WHERE run_id = %s;
                            """,
                            (
                                results["raw_orders"],
                                results["staging_orders"],
                                results["quarantined_orders"],
                                results["customers"],
                                results["fact_orders"],
                                run_id,
                            ),
                        )

                logger.info(
                    "PIPELINE RUN %s COMPLETED SUCCESSFULLY",
                    run_id,
                )

            except Exception as error:

                # ETL transaction has rolled back.
                # Record failure separately.
                with conn.cursor() as cursor:
                    cursor.execute(
                        """
                        UPDATE analytics.pipeline_runs
                        SET
                            finished_at = CURRENT_TIMESTAMP,
                            status = 'failed',
                            error_message = %s
                        WHERE run_id = %s;
                        """,
                        (str(error)[:4000], run_id),
                    )

                raise

    except Exception:

        logger.exception(
            "ETL PIPELINE FAILED | Run ID: %s",
            run_id,
        )

        raise

    logger.info("=" * 55)
    logger.info("ETL PIPELINE FINISHED")
    logger.info("=" * 55)


if __name__ == "__main__":
    main()
