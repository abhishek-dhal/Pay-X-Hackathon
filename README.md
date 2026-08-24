# payX Payment Gateway

A payment transaction processing API built as part of the **payX Engineering Challenge**.

The project implements a Phoenix API using Elixir and Ecto with SQLite as the persistence layer. The transaction flow is designed around layered validation, idempotent request handling, and extensible transaction processing.

---

## Technology Stack

- **Elixir 1.14+**
- **Phoenix Framework**
- **Ecto**
- **SQLite**
- **Phoenix PubSub** (planned/partial)
- **Git**
- **Postman / cURL** for API testing

---

## Project Status

### Implemented

- Phoenix API-only application
- SQLite database with Ecto
- Database migrations
- Seed data for development
- Merchant API-key authentication
- Transaction creation API
- Payment method validation
- Amount validation
- Per-transaction limits
- Merchant daily transaction limits
- Idempotency-Key validation
- Idempotent transaction handling
- Customer email validation for compliance
- Basic compliance transaction flagging/validation structure
- Automated formatting with `mix format`
- Compilation with `mix compile`

### Partially Implemented / Remaining

- Complete five-layer validation pipeline
- Full compliance flag persistence and response handling
- Risk / velocity validation
- Phoenix PubSub event publishing
- Event subscribers and webhook simulation
- Dead Letter Queue and retry mechanism
- Back-pressure handling
- Full concurrency-control requirements
- Complete assessment test-suite coverage
- Complete document analysis and decision log

---

## Architecture

The transaction API is designed around the following validation pipeline:

```text
Request
   |
   v
Schema Validation
   |
   v
Entity Validation
   |
   v
Business Rules
   |
   v
Compliance
   |
   v
Risk
   |
   v
Transaction Creation
   |
   v
Transaction Event
```

The pipeline is intended to stop at the first failure.

### Validation Layers

| Layer | Prefix | HTTP Status | Responsibility |
|---|---|---:|---|
| Schema | `SCHEMA_` | 400 | Validate required fields, types and formats |
| Entity | `ENTITY_` | 403 | Validate merchant existence, activity and KYC |
| Business Rules | `RULE_` | 422 | Validate transaction and merchant limits |
| Compliance | `COMPLIANCE_` | 201 | Flag large transactions for review |
| Risk | `RISK_` | 429 | Detect excessive transaction velocity |

---

## API

### Create Transaction

```http
POST /api/transactions
```

### Required Headers

```text
X-Api-Key
Idempotency-Key
Content-Type: application/json
```

### Example Request

```json
{
  "amount": "1500",
  "currency": "INR",
  "payment_method_id": "upi",
  "reference_id": "ORDER-001",
  "customer_email": "customer@example.com",
  "customer_phone": "+919876543210"
}
```

### Example Response

```json
{
  "status": "processing",
  "currency": "INR",
  "transaction_id": "txn_abc123",
  "amount": "1500",
  "payment_method": "upi",
  "reference_id": "ORDER-001"
}
```

---

## Idempotency

The API requires an `Idempotency-Key` for transaction creation.

For two identical requests using the same merchant and idempotency key:

```text
First request
    |
    +--> 201 Created
    |    txn_abc123
    |
Second identical request
    |
    +--> 200 OK
         txn_abc123
```

The second request returns the existing transaction rather than creating a duplicate transaction.

---

## Compliance

The compliance layer is intended to identify transactions requiring additional review.

For example:

```text
Transaction amount > ₹200,000
            |
            v
      Compliance check
            |
            v
     Flag for review
```

The intended assessment behavior is that a compliance flag should not necessarily reject the transaction. The transaction should succeed while being marked for review.

---

## Business Rules

The current transaction validation includes:

- Amount must be greater than zero
- Payment method must exist and be active
- Amount must be within payment-method limits
- Amount must be within merchant per-transaction limit
- Amount must be within merchant daily transaction limit
- Required customer information is validated where required by compliance

---

## Database

SQLite is used through Ecto.

Development database:

```text
isupayx_dev.db
```

Test database:

```text
isupayx_test.db
```

Database files are intentionally excluded from Git using `.gitignore`.

### Migrations

Create/update database structure with:

```bash
mix ecto.migrate
```

### Seeds

Insert development/master data with:

```bash
mix run priv/repo/seeds.exs
```

---

## Running the Project

### Install dependencies

```bash
mix deps.get
```

### Create database

```bash
mix ecto.create
```

### Run migrations

```bash
mix ecto.migrate
```

### Seed development data

```bash
mix run priv/repo/seeds.exs
```

### Start Phoenix server

```bash
mix phx.server
```

The API will normally be available at:

```text
http://localhost:4000
```

---

## Testing with cURL

Example successful transaction:

```bash
curl -i -X POST \
  -H "Content-Type: application/json" \
  -H "X-Api-Key: test_key_merchant_001" \
  -H "Idempotency-Key: TEST-001" \
  -d '{
    "amount": "1500",
    "currency": "INR",
    "payment_method_id": "upi",
    "reference_id": "ORDER-001",
    "customer_email": "test@example.com"
  }' \
  http://localhost:4000/api/transactions
```

### Idempotency Test

Run the same request twice with the same:

```text
X-Api-Key
Idempotency-Key
request body
```

Expected behavior:

```text
First request  -> 201 Created
Second request -> 200 OK
```

Both responses should contain the same `transaction_id`.

---

## Formatting and Compilation

Format the project:

```bash
mix format
```

Compile:

```bash
mix compile
```

Run tests:

```bash
mix test
```

---

## Database Design

The application uses Ecto schemas to represent the main entities involved in transaction processing.

The primary entities include:

- Merchants
- Payment Methods
- Transactions

Transactions contain information such as:

- Transaction ID
- Merchant
- Payment Method
- Amount
- Currency
- Reference ID
- Customer information
- Status
- Idempotency Key
- Timestamps

---

## Error Handling

The current API returns errors using HTTP status codes and an error message.

Example:

```json
{
  "error": "Idempotency-Key is required"
}
```

Example:

```text
HTTP/1.1 400 Bad Request
```

The final assessment implementation is intended to use structured error responses containing:

- Error code
- Message
- Layer
- Details
- Request metadata

---

## Project Structure

```text
.
├── config/
├── lib/
│   ├── isupayx/
│   │   ├── schemas/
│   │   └── ...
│   └── isupayx_web/
│       ├── controllers/
│       ├── router.ex
│       └── ...
├── priv/
│   └── repo/
│       ├── migrations/
│       └── seeds.exs
├── test/
├── mix.exs
├── mix.lock
├── README.md
└── .gitignore
```

---

## Engineering Decisions

### Why Phoenix?

Phoenix provides a lightweight and productive framework for building HTTP APIs in Elixir. It also provides useful primitives such as Plug, supervision trees and PubSub that are relevant to a transaction-processing system.

### Why SQLite?

SQLite was explicitly required by the assessment and is sufficient for simulating persistence without introducing external infrastructure.

### Why Ecto?

Ecto provides:

- Database abstraction
- Schemas
- Changesets
- Queries
- Migrations
- Transaction support

These are useful for implementing the transaction-processing workflow.

---

## Known Limitations

This implementation was developed under a limited assessment timeframe.

Known incomplete areas include:

1. Complete compliance flag persistence and response representation.
2. Risk velocity checking.
3. Full five-layer structured error responses.
4. Complete Phoenix PubSub event architecture.
5. Subscriber failure handling and dead-letter queue.
6. Exponential retry mechanism.
7. Back-pressure handling.
8. Full concurrency-control implementation.
9. Complete assessment test-suite coverage.
10. Complete specification contradiction analysis and decision log.

These limitations are documented intentionally rather than being represented as completed features.

---

## Future Improvements

With additional development time, the next priorities would be:

1. Complete the five-layer validation pipeline.
2. Implement compliance flags as transaction state/data.
3. Implement the risk velocity layer.
4. Add concurrency-safe transaction processing.
5. Implement Phoenix PubSub events.
6. Add retry and dead-letter handling.
7. Add comprehensive automated tests.
8. Complete `decision_log.md`.
9. Improve structured API error responses.
10. Add observability and better transaction audit logging.

---

## Assessment Focus

The implementation focuses on demonstrating:

- Elixir/Phoenix development
- Ecto and SQLite usage
- Layered validation
- Idempotency
- Database modelling
- API design
- Incremental engineering decisions
- Testing and debugging
- Honest documentation of incomplete work

---

## Author

**Abhisek Dhal**

Built as part of the **payX Engineering Challenge**.