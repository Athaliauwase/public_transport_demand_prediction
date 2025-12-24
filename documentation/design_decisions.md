# Design Decisions
## Public Transport Demand Prediction System

---

## Document Information

**Project:** Public Transport Demand Prediction  
**Version:** 1.0  
**Last Updated:** [Date]

---

## Table of Contents

1. [Introduction](#introduction)
2. [Database Design Decisions](#database-design-decisions)
3. [Schema Design Choices](#schema-design-choices)
4. [PL/SQL Component Decisions](#plsql-component-decisions)
5. [Performance Optimization Decisions](#performance-optimization-decisions)
6. [Security and Audit Decisions](#security-and-audit-decisions)
7. [Data Type Choices](#data-type-choices)
8. [Trade-offs and Alternatives](#trade-offs-and-alternatives)

---

## Introduction

This document explains the key design decisions made during the development of the Public Transport Demand Prediction system. Each decision is documented with its rationale, alternatives considered, and the reasoning behind the final choice.

### Design Goals

1. **Data Integrity:** Ensure accurate and consistent data across all tables
2. **Performance:** Optimize for fast analytical queries on large datasets
3. **Scalability:** Support growth in routes, vehicles, and historical data
4. **Maintainability:** Create clear, well-organized code and schema
5. **Auditability:** Track all changes for compliance and troubleshooting
6. **Flexibility:** Allow for future enhancements and integrations

---

## Database Design Decisions

### 1. Normalization to Third Normal Form (3NF)

**Decision:** Design the database to 3NF with minimal controlled denormalization.

**Rationale:**
- **Data Integrity:** Eliminates redundancy and update anomalies
- **Consistency:** Ensures single source of truth for each data element
- **Maintenance:** Easier to update data in one location
- **Storage Efficiency:** Reduces data duplication

**Alternatives Considered:**
- **Denormalized Design:** Would improve query performance but sacrifice data integrity
- **Star Schema:** Better for pure data warehousing but unnecessarily complex for operational system

**Trade-offs:**
- More complex queries requiring joins
- Slightly slower for some read operations
- **Accepted because:** Data integrity is paramount for operational decisions

**Example:**
Instead of storing route_name in TRIPS table, we reference ROUTES table, ensuring route information is updated in one place.

---

### 2. Separate ROUTE_STOPS Junction Table

**Decision:** Create a dedicated junction table with additional attributes rather than a simple many-to-many table.

**Rationale:**
- **Sequence Information:** Stores the order of stops on each route
- **Distance Tracking:** Maintains cumulative distance from start
- **Travel Time:** Records average time between stops
- **Analytical Value:** Enables detailed route analysis

**Alternatives Considered:**
- **Simple Junction:** Just route_id and stop_id (loses valuable information)
- **Embedded Array:** Store stop sequence in ROUTES as JSON/array (violates normalization)

**Trade-offs:**
- More complex queries to retrieve complete route paths
- Additional storage space
- **Accepted because:** The analytical benefits outweigh the complexity

---

### 3. Granular Ridership Data (Per Stop, Per Trip)

**Decision:** Record boarding and alighting counts at each stop for each trip, rather than aggregate data.

**Rationale:**
- **Detailed Analysis:** Enables stop-level demand patterns
- **Peak Identification:** Identifies specific stops with high activity
- **Route Optimization:** Shows which segments are most utilized
- **Trend Analysis:** Supports time-series analysis at granular level

**Alternatives Considered:**
- **Trip-Level Only:** Record total ridership per trip (loses stop-level insights)
- **Daily Aggregates:** Store only daily totals (insufficient for peak hour analysis)

**Trade-offs:**
- Significantly larger data volume (potentially millions of records)
- More complex aggregation queries
- **Accepted because:** Granular data is essential for optimization objectives

**Example:**
With per-stop data, we can identify that Route 101's morning rush is concentrated at stops 3-5, not uniformly distributed.

---

### 4. Separate SCHEDULES and TRIPS Tables

**Decision:** Maintain distinct tables for planned schedules and actual executed trips.

**Rationale:**
- **Schedule vs. Actual:** Clear separation between planned and actual operations
- **Delay Tracking:** Easy comparison to calculate delays and performance
- **Historical Analysis:** Preserve schedule history even after trips complete
- **Flexibility:** Schedules can be modified without affecting trip records

**Alternatives Considered:**
- **Single Table:** Combine schedules and trips with flags (confuses planned vs actual)
- **Trips Only:** Record only actual trips (loses planned schedule information)

**Trade-offs:**
- Additional table to maintain
- Queries require joining both tables
- **Accepted because:** Separation of concerns is critical for performance analysis

---

### 5. Comprehensive Audit Logging

**Decision:** Implement trigger-based audit logging for all critical tables with JSON-formatted change tracking.

**Rationale:**
- **Compliance:** Required for operational and financial auditing
- **Troubleshooting:** Essential for investigating data issues
- **Security:** Tracks who made what changes when
- **Recovery:** Enables data reconstruction if needed

**Alternatives Considered:**
- **Database Flashback:** Oracle built-in flashback queries (limited retention)
- **External Logging:** Application-level logging (incomplete, bypassable)
- **No Auditing:** Simpler but unacceptable for production system

**Trade-offs:**
- Performance overhead on DML operations (estimated 5-10%)
- Storage requirements for audit data
- **Accepted because:** Auditability is non-negotiable for operational systems

**Implementation Choice:**
Using CLOB with JSON format for old_values and new_values provides flexibility and human-readability.

---

## Schema Design Choices

### 6. VEHICLE_TYPES Lookup Table

**Decision:** Create a separate VEHICLE_TYPES table rather than storing type information directly in VEHICLES.

**Rationale:**
- **Consistency:** Ensures all vehicles of same type have identical specifications
- **Maintenance:** Update type specifications in one place
- **Categorization:** Easy to query and analyze by vehicle type
- **Extensibility:** Simple to add new vehicle types

**Alternatives Considered:**
- **Direct Attributes:** Store capacity, fuel_type directly in VEHICLES (redundant)
- **ENUM Type:** Use Oracle user-defined types (less flexible)

**Trade-offs:**
- Extra join required for full vehicle information
- **Accepted because:** Normalization benefits outweigh join cost

---

### 7. Timestamp vs. Date for Time Fields

**Decision:** Use TIMESTAMP for operational times (departure, arrival) and DATE for schedule dates.

**Rationale:**
- **Precision:** TIMESTAMP captures exact moment for operational data
- **Delay Calculation:** Minute-level precision needed for delay analysis
- **Time Zones:** TIMESTAMP supports timezone awareness if needed
- **Performance:** DATE sufficient for non-time-critical fields

**Fields Using TIMESTAMP:**
- actual_departure, actual_arrival (TRIPS)
- departure_time, arrival_time (SCHEDULES)
- timestamp (RIDERSHIP)
- transaction_time (TRANSACTIONS)

**Fields Using DATE:**
- created_date, hire_date, effective_date, end_date
- trip_date (DATE only, time stored in actual_departure)

---

### 8. Nullable vs. Not Null Constraints

**Decision:** Strict NOT NULL constraints on critical operational fields, nullable on optional descriptive fields.

**Rationale:**
- **Data Quality:** Forces data completeness where required
- **Query Reliability:** Prevents NULL-related query errors
- **Business Rules:** Reflects mandatory vs. optional information

**Key NOT NULL Fields:**
- All foreign keys (referential integrity)
- Business identifiers (route_name, vehicle_number)
- Core operational data (departure times, ridership counts)

**Nullable Fields:**
- Optional descriptive information (phone numbers, descriptions)
- Fields populated later (actual_arrival for in-progress trips)
- Reference fields that may not apply (schedule_id for ad-hoc trips)

---

### 9. Status Field Design Pattern

**Decision:** Use VARCHAR2 status fields with CHECK constraints rather than boolean flags.

**Rationale:**
- **Extensibility:** Easy to add new status values
- **Readability:** Self-documenting values (e.g., 'ACTIVE', 'MAINTENANCE')
- **Multiple States:** Supports more than two states
- **Query Clarity:** Status-based queries are more intuitive

**Status Fields:**
- ROUTES.status: ACTIVE, INACTIVE, MAINTENANCE
- VEHICLES.status: ACTIVE, MAINTENANCE, RETIRED
- DRIVERS.status: ACTIVE, ON_LEAVE, TERMINATED
- TRIPS.status: SCHEDULED, IN_PROGRESS, COMPLETED, CANCELLED

**Alternative Considered:**
- Multiple Boolean flags (is_active, is_maintenance) - harder to maintain consistency

---

### 10. Composite Primary Key for ROUTE_STOPS

**Decision:** Use composite key (route_id, stop_id, stop_sequence) instead of surrogate key.

**Rationale:**
- **Natural Identifier:** The combination uniquely identifies a route-stop relationship
- **Query Efficiency:** No need to join to find the natural key
- **Data Integrity:** Prevents duplicate stop sequences on same route
- **Semantic Meaning:** Key has business meaning

**Alternatives Considered:**
- **Surrogate Key:** Add route_stop_id as primary key (adds unnecessary indirection)

**Trade-offs:**
- Larger index size
- More complex foreign key references
- **Accepted because:** Natural key better represents the business relationship

---

## PL/SQL Component Decisions

### 11. Package Organization Strategy

**Decision:** Organize related procedures and functions into packages by functional area.

**Packages Planned:**
- **PKG_ANALYTICS:** Peak hour analysis, demand prediction, efficiency calculations
- **PKG_REPORTING:** Report generation utilities
- **PKG_DATA_VALIDATION:** Data quality checks and validation

**Rationale:**
- **Modularity:** Related functionality grouped together
- **Maintainability:** Easier to locate and update code
- **Performance:** Package state can cache frequently used data
- **Encapsulation:** Private procedures hidden from external access
- **Compilation:** Package body changes don't require recompilation of dependents

**Alternative Considered:**
- **Individual Procedures:** Simpler but harder to manage at scale

---

### 12. Trigger Design for Auditing

**Decision:** Use AFTER triggers for audit logging rather than BEFORE triggers.

**Rationale:**
- **Transaction Completion:** Ensures changes actually committed
- **Performance:** Doesn't block the main DML operation
- **Error Handling:** Audit failures don't prevent business operations
- **Compound Triggers:** Can use compound triggers to minimize context switches

**Implementation:**
```sql
-- AFTER INSERT OR UPDATE OR DELETE trigger pattern
-- Logs old and new values in JSON format
-- Captures USER, SYSTIMESTAMP, and session info
```

**Alternative Considered:**
- **BEFORE Triggers:** Would validate before change but prevent logging of actual final values

---

### 13. Function Return Types

**Decision:** Use appropriate return types based on function purpose:
- **NUMBER:** For calculations (efficiency scores, occupancy rates)
- **VARCHAR2:** For status determinations
- **SYS_REFCURSOR:** For result sets in reporting functions

**Rationale:**
- **Type Safety:** Proper types prevent errors
- **Performance:** Appropriate types optimize memory and processing
- **Usability:** Return types match expected usage patterns

---

### 14. Error Handling Strategy

**Decision:** Implement comprehensive exception handling in all PL/SQL components.

**Standard Pattern:**
```sql
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        -- Handle gracefully
    WHEN OTHERS THEN
        -- Log error
        -- Raise custom application error
        RAISE_APPLICATION_ERROR(-20001, 'Descriptive message');
END;
```

**Rationale:**
- **Robustness:** Prevents silent failures
- **Debugging:** Clear error messages aid troubleshooting
- **User Experience:** Meaningful error messages for users
- **Transaction Safety:** Proper rollback on errors

---

## Performance Optimization Decisions

### 15. Indexing Strategy

**Decision:** Implement strategic indexes on:
- All primary keys (automatic)
- All foreign keys (manual)
- Frequently queried date fields
- Status columns used in WHERE clauses
- Composite indexes on common query patterns

**Rationale:**
- **Query Performance:** Dramatically speeds up searches and joins
- **Analytical Queries:** Time-based indexes critical for trend analysis
- **Foreign Key Performance:** Oracle doesn't automatically index FKs

**Key Indexes:**
- `IDX_TRIPS_DATE` on trip_date (most common query filter)
- `IDX_RIDERSHIP_TIME` on timestamp (time-series analysis)
- `IDX_TRANS_TIME` on transaction_time (revenue queries)

**Trade-offs:**
- Storage overhead (estimated 15-20% of table size)
- DML performance impact (estimated 5-10% slower inserts)
- **Accepted because:** Read performance is priority for analytics

---

### 16. Materialized Views for Aggregations

**Decision:** Create materialized views for frequently accessed aggregations:
- **MV_MONTHLY_RIDERSHIP:** Pre-computed monthly totals
- **MV_ROUTE_STATISTICS:** Cached route-level metrics

**Rationale:**
- **Performance:** Instant results for complex aggregations
- **Consistency:** Scheduled refresh ensures data currency
- **Resource Efficiency:** Reduces real-time computation load

**Refresh Strategy:**
- **MV_MONTHLY_RIDERSHIP:** COMPLETE refresh daily at 2 AM
- **MV_ROUTE_STATISTICS:** FAST refresh hourly

**Trade-offs:**
- Storage space for materialized data
- Potential staleness between refreshes
- **Accepted because:** Performance gain justifies trade-offs

---

### 17. Partitioning Strategy (Future Enhancement)

**Decision:** Design RIDERSHIP and TRANSACTIONS tables with future range partitioning by date.

**Rationale:**
- **Performance:** Partition pruning eliminates scanning old data
- **Maintenance:** Easier to archive/purge old partitions
- **Scalability:** Critical for tables with millions of rows

**Proposed Partitions:**
- Monthly partitions for recent data (last 24 months)
- Quarterly partitions for historical data (older than 24 months)

**Current Status:**
- Not implemented initially to keep setup simple
- Schema designed to allow easy addition of partitioning later

---

### 18. Statistics Collection

**Decision:** Enable automatic statistics gathering but supplement with manual collection for critical tables.

**Schedule:**
- **Automatic:** Oracle auto-statistics job nightly
- **Manual:** After bulk loads or significant data changes
- **Critical Tables:** RIDERSHIP, TRIPS (analyzed weekly)

**Rationale:**
- **Query Optimization:** Cost-based optimizer requires current statistics
- **Performance:** Outdated statistics lead to poor execution plans

---

## Security and Audit Decisions

### 19. Access Control Model

**Decision:** Implement role-based access control with three primary roles:

**TRANSPORT_ADMIN:**
- Full DDL and DML privileges
- Execute privileges on all procedures
- Modify schema objects

**TRANSPORT_APP:**
- Execute privileges on procedures/packages only
- No direct table access
- All operations through stored procedures

**TRANSPORT_READONLY:**
- SELECT privileges on views only
- No direct table access
- Cannot execute modification procedures

**Rationale:**
- **Security:** Least privilege principle
- **Control:** Enforces business logic through procedures
- **Audit:** Easier to track who did what
- **Flexibility:** Easy to add new roles

---

### 20. Sensitive Data Handling

**Decision:** Encrypt sensitive columns and implement data masking for non-production environments.

**Sensitive Data:**
- Driver personal information (license numbers, phone)
- Payment transaction details
- User session information

**Approach:**
- Oracle Transparent Data Encryption (TDE) for data at rest
- Data masking for development/test environments

**Rationale:**
- **Compliance:** Meet data protection regulations
- **Privacy:** Protect personal information
- **Security:** Prevent unauthorized access

---

## Data Type Choices

### 21. NUMBER vs. INTEGER

**Decision:** Use NUMBER with precision for all numeric fields.

**Rationale:**
- **Precision Control:** Explicit precision prevents overflow
- **Decimal Support:** Required for amounts and distances
- **Standards:** NUMBER is Oracle's native numeric type

**Examples:**
- `NUMBER(10)` for IDs (supports up to 10 billion records)
- `NUMBER(6,2)` for distances (up to 9999.99 km)
- `NUMBER(8,2)` for monetary amounts

---

### 22. VARCHAR2 vs. CHAR

**Decision:** Use VARCHAR2 for all text fields except single-character flags.

**VARCHAR2 Fields:**
- Variable-length text (names, descriptions)
- Saves storage space
- More flexible

**CHAR Fields:**
- accessibility (Y/N flags)
- Fixed single character
- Slight performance benefit for equality comparisons

---

### 23. CLOB for Audit Data

**Decision:** Use CLOB for old_values and new_values in AUDIT_LOG.

**Rationale:**
- **Flexibility:** Can store JSON of any size
- **Future-Proof:** Accommodates table structure changes
- **Readability:** JSON format is human-readable and parseable

**Alternative Considered:**
- **Multiple Columns:** Separate column for each tracked field (inflexible)
- **BLOB with Binary:** Less readable, harder to query

---

## Trade-offs and Alternatives

### 24. Real-Time vs. Batch Processing

**Decision:** Support both real-time inserts and batch loading for ridership data.

**Real-Time Processing:**
- Immediate data availability
- Suitable for automated sensors
- Higher transaction overhead

**Batch Processing:**
- More efficient for bulk loads
- Suitable for manual counts
- Delayed data availability

**Implementation:**
- Provide both INSERT statements and bulk load procedures
- Use direct path loading for large batches

---

### 25. Stored Procedures vs. Application Logic

**Decision:** Implement business logic in database stored procedures rather than application tier.

**Rationale:**
- **Performance:** Reduces network round-trips
- **Consistency:** Single source of business logic
- **Security:** Controlled access through procedures
- **Reusability:** Multiple applications can use same procedures

**Trade-offs:**
- Less flexibility for complex application logic
- Harder to unit test
- Tied to Oracle database
- **Accepted because:** Analytics-heavy operations benefit from database processing

---

### 26. Immediate vs. Deferred Constraint Checking

**Decision:** Use immediate constraint checking (Oracle default) for all constraints.

**Rationale:**
- **Data Integrity:** Catch errors immediately
- **Debugging:** Easier to identify problematic operations
- **Consistency:** Ensures database always in valid state

**Alternative:**
- **Deferred Constraints:** Would allow temporary constraint violations within transaction
- Not needed for this application's use cases

---

### 27. Cascade vs. Restrict on Delete

**Decision:** Mixed approach based on relationship type:

**CASCADE:**
- ROUTE_STOPS when ROUTES deleted (stops are route-specific)
- RIDERSHIP when TRIPS deleted (ridership meaningless without trip)
- SCHEDULES when ROUTES deleted (schedules belong to routes)

**RESTRICT:**
- VEHICLES when VEHICLE_TYPES deleted (preserve vehicle data)
- TRIPS when DRIVERS deleted (preserve trip history)
- TRIPS when VEHICLES deleted (preserve trip history)

**SET NULL:**
- TRIPS when SCHEDULES deleted (preserve trip even if schedule removed)

**Rationale:**
- **Data Preservation:** Avoid accidental loss of historical data
- **Referential Integrity:** Maintain data relationships
- **Business Rules:** Reflect real-world operational needs

---

### 28. Sequence vs. Identity Columns

**Decision:** Use sequences for generating primary key values.

**Rationale:**
- Compatible with Oracle 12c and earlier versions
- More control over sequence behavior
- Can pre-generate IDs if needed

---

## Summary of Key Decisions

| Decision Area | Choice Made | Primary Reason |
|---------------|-------------|----------------|
| Normalization | 3NF | Data integrity |
| Auditing | Trigger-based with JSON | Complete tracking |
| Time Precision | TIMESTAMP for operations | Delay calculations |
| Indexing | Strategic on FKs and dates | Query performance |
| PL/SQL Organization | Packages by function | Maintainability |
| Access Control | Role-based | Security |
| Ridership Granularity | Per stop, per trip | Detailed analysis |
| Status Fields | VARCHAR2 with CHECK | Extensibility |

---

*Document Version: 1.0*  
*Last Updated: [Date]*