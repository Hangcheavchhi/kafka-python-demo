
import json
from datetime import datetime, timezone
from confluent_kafka import Producer


# ==========================================
# 1. Connect to Kafka
# ==========================================

producer = Producer({
    "bootstrap.servers": "localhost:9092"
})

TOPIC = "ecommerce-orders"


# ==========================================
# 2. Define multiple order events
# ==========================================

orders = [
    {
        "order_id": "ORDER-007",
        "customer_id": "",
        "amount": -50,
        "status": "unknown"
    }
]
# ==========================================
# 3. Track message delivery
# ==========================================

delivered_count = 0
failed_count = 0


def delivery_report(err, msg):
    global delivered_count, failed_count

    if err:
        failed_count += 1
        print(f"Delivery failed: {err}")
    else:
        delivered_count += 1
        print(
            f"Delivered: {msg.key().decode('utf-8')} "
            f"| Topic: {msg.topic()} "
            f"| Partition: {msg.partition()} "
            f"| Offset: {msg.offset()}"
        )


# ==========================================
# 4. Publish all order events
# ==========================================

print(f"Sending {len(orders)} order events to Kafka...\n")

for order in orders:

    # Add event timestamp
    order["created_at"] = datetime.now(
        timezone.utc
    ).isoformat()

    # Convert Python dictionary into JSON
    message_value = json.dumps(order)

    # Publish message
    producer.produce(
        topic=TOPIC,
        key=order["order_id"],
        value=message_value,
        callback=delivery_report
    )

    print(f"Queued: {order['order_id']}")


# ==========================================
# 5. Wait for all messages to be delivered
# ==========================================

remaining = producer.flush(timeout=30)

print("\n========== PRODUCER SUMMARY ==========")
print(f"Total orders: {len(orders)}")
print(f"Successfully delivered: {delivered_count}")
print(f"Failed deliveries: {failed_count}")
print(f"Still waiting for delivery: {remaining}")
print("======================================")
