import json
import getpass

import psycopg
from confluent_kafka import Consumer

# =====================================
# 1. PostgreSQL connection
# =====================================

password = getpass.getpass("PostgreSQL password: ")

db = psycopg.connect(
    host="localhost",
    port=5432,
    dbname="ecommerce_streaming",
    user="postgres",
    password=password
)
print("Connected to PostgreSQL!")


# =====================================
# 2. Kafka connection
# =====================================

consumer = Consumer({
    "bootstrap.servers": "localhost:9092",
    "group.id": "ecommerce-postgres-group",
    "auto.offset.reset": "earliest",
    "enable.auto.commit": False
})

consumer.subscribe(["ecommerce-orders"])

print("Listening for order events...")


# =====================================
# 3. Process incoming events
# =====================================

try:
    while True:

        msg = consumer.poll(1.0)

        if msg is None:
            continue

        if msg.error():
            print("Kafka error:", msg.error())
            continue

        try:
            # Convert Kafka message into Python dictionary
            order = json.loads(msg.value().decode("utf-8"))

            # Insert event into PostgreSQL
            with db.cursor() as cur:
                cur.execute(
                    """
                    INSERT INTO raw.order_events (
                        order_id,
                        customer_id,
                        amount,
                        status,
                        created_at,
                        kafka_topic,
                        kafka_partition,
                        kafka_offset
                    )
                    VALUES (
                        %s, %s, %s, %s, %s, %s, %s, %s
                    )
                    ON CONFLICT (order_id) DO NOTHING;
                    """,
                    (
                        order["order_id"],
                        order["customer_id"],
                        order["amount"],
                        order["status"],
                        order["created_at"],
                        msg.topic(),
                        msg.partition(),
                        msg.offset()
                    )
                )

                inserted = cur.rowcount

            # First commit the database transaction
            db.commit()

            # Then commit the Kafka message offset
            consumer.commit(
                message=msg,
                asynchronous=False
            )

            if inserted:
                print(
                    f"Inserted order: {order['order_id']}"
                )
            else:
                print(
                    f"Duplicate ignored: {order['order_id']}"
                )

        except Exception as e:
            db.rollback()
            print("Processing failed:", e)
            print("Stopping consumer to avoid skipping this event.")
            break

except KeyboardInterrupt:
    print("\nConsumer stopped.")

finally:
    consumer.close()
    db.close()
    print("Connections closed.")
