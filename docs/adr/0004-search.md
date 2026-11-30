# ADR-0004: Postgres full-text search at launch

- **Status:** Accepted
- **Date:** 2026-11-30

## Context
Search must handle Hebrew and English, ingredient terms, filters, and typos. A dedicated search engine is another stateful service to run and keep in sync.

## Decision
At launch, use a Postgres `tsvector` (weighted title, tags and ingredients, description) with a per-language config, plus `pg_trgm` for typo tolerance and suggestions. Filters are SQL predicates on indexed columns. All search goes through a `SearchService` interface.

## Consequences
There is one database to operate. Relevance tuning is limited, and Hebrew stemming is basic (the `simple` config plus trigram matching). **We will revisit when** p95 search latency exceeds 300 ms, the corpus passes 1M recipes, or relevance complaints become a top issue. In that case we will move to Meilisearch or OpenSearch, kept in sync through outbox events, behind the same interface.
