# Learning Notes

## Kafka concepts
- Broker: Kafka server that accepts, stores, and serves records.
- Topic: named stream of related records.
- Producer: application that publishes records.
- Consumer: application that reads records.
- Partition: ordered subdivision of a topic.
- Offset: position of a record within a partition.
- Consumer group: consumers that coordinate reading a topic.

## PostgreSQL layers
- Raw: incoming source records.
- Staging: cleaned and standardized records.
- Analytics: reporting-oriented fact and dimension tables.

## Current limitation
The current demo producer sends a single hard-coded order. The next exercise is to produce multiple events and test duplicate delivery, incremental transformations, and data quality behavior.
