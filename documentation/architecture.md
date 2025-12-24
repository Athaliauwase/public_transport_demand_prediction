# System Architecture
## Public Transport Demand Prediction System

---

## Table of Contents
1. [Overview](#overview)
2. [System Architecture](#system-architecture)
3. [Database Schema](#database-schema)
4. [Entity Relationship Diagram](#entity-relationship-diagram)
5. [Table Descriptions](#table-descriptions)
6. [PL/SQL Components](#plsql-components)
7. [Data Flow](#data-flow)
8. [Security Architecture](#security-architecture)

---

## Overview

The Public Transport Demand Prediction system is built on Oracle Database using a normalized relational model. The architecture supports comprehensive ridership tracking, route management, and analytical processing to enable data-driven decision-making for public transport optimization.

### Design Principles

- **Normalization:** Database designed to 3NF to eliminate redundancy and ensure data integrity
- **Scalability:** Schema supports growth in routes, vehicles, and historical data
- **Performance:** Strategic indexing and materialized views for fast query execution
- **Auditability:** Comprehensive audit trails for all critical data modifications
- **Modularity:** PL/SQL packages organize related functionality for maintainability

---

## System Architecture

### Three-Tier Architecture

```
┌─────────────────────────────────────────┐
│     Presentation Layer                  │
│  (Oracle Enterprise Manager, Reports)   │
└─────────────────┬───────────────────────┘
                  │
┌─────────────────▼───────────────────────┐
│     Application Logic Layer             │
│  - PL/SQL Stored Procedures             │
│  - Functions & Packages                 │
│  - Triggers                             │
│  - Views & Materialized Views           │
└─────────────────┬───────────────────────┘
                  │
┌─────────────────▼───────────────────────┐
│     Data Layer                          │
│  - Core Tables (Routes, Vehicles, etc.) │
│  - Audit Tables                         │
│  - Indexes & Constraints                │
└─────────────────────────────────────────┘
```

### Component Architecture

**Core Data Management:**
- Master data tables (routes, stops, vehicles, drivers)
- Transactional data tables (trips, ridership records)
- Reference data tables (vehicle types, route types)

**Business Logic Layer:**
- Peak hour calculation procedures
- Route efficiency analysis functions
- Demand forecasting algorithms
- Report generation packages

**Audit & Monitoring:**
- DML triggers for change tracking
- Audit log tables
- Database monitoring via OEM

---

## Database Schema

### Core Entities

The database consists of 12 main tables organized into logical groups:

#### 1. Infrastructure Tables
- **ROUTES:** Public transport routes with origin/destination
- **STOPS:** Physical bus/train stops locations
- **ROUTE_STOPS:** Junction table mapping stops to routes with sequence

#### 2. Fleet Management Tables
- **VEHICLE_TYPES:** Categories of vehicles (bus, train, tram)
- **VEHICLES:** Individual vehicles with capacity and status
- **DRIVERS:** Driver information and assignments

#### 3. Operational Tables
- **SCHEDULES:** Planned departure/arrival times for routes
- **TRIPS:** Actual trips executed by vehicles on routes
- **RIDERSHIP:** Passenger boarding/alighting at each stop

#### 4. Revenue Tables
- **FARE_STRUCTURE:** Pricing rules for different route segments
- **TRANSACTIONS:** Ticket purchases and payment records

#### 5. Audit Tables
- **AUDIT_LOG:** Complete audit trail of data changes

---

## Entity Relationship Diagram

### Conceptual ERD

```
┌──────────────┐         ┌──────────────┐         ┌──────────────┐
│   ROUTES     │────────<│ ROUTE_STOPS  │>────────│    STOPS     │
│              │         │              │         │              │
│ PK: route_id │         │ PK: stop_seq │         │ PK: stop_id  │
└──────┬───────┘         └──────────────┘         └──────────────┘
       │                                                    
       │ 1:N                                               
       │                                                    
┌──────▼───────┐         ┌──────────────┐         ┌──────────────┐
│  SCHEDULES   │         │   VEHICLES   │────────<│VEHICLE_TYPES │
│              │         │              │         │              │
│ PK: sched_id │         │ PK: vehic_id │         │ PK: type_id  │
└──────┬───────┘         └──────┬───────┘         └──────────────┘
       │                        │                                  
       │ 1:N                    │ N:1                              
       │                        │                                  
┌──────▼────────────────────────▼─┐       ┌──────────────┐        
│           TRIPS                  │──────<│   DRIVERS    │        
│                                  │       │              │        
│ PK: trip_id                      │       │ PK: driv_id  │        
└──────┬───────────────────────────┘       └──────────────┘        
       │                                                            
       │ 1:N                                                        
       │                                                            
┌──────▼───────┐         ┌──────────────┐                         
│  RIDERSHIP   │         │FARE_STRUCTURE│                         
│              │         │              │                         
│ PK: rider_id │         │ PK: fare_id  │                         
└──────┬───────┘         └──────┬───────┘                         
       │                        │                                  
       │ N:1                    │ 1:N                              
       │                        │                                  
       └────────────┬───────────┘                                  
                    │                                              
             ┌──────▼───────┐                                      
             │TRANSACTIONS  │                                      
             │              │                                      
             │ PK: trans_id │                                      
             └──────────────┘                                      
```

### Physical Schema Relationships

**Key Relationships:**

1. **ROUTES → SCHEDULES** (1:N)
   - One route has many scheduled departure times

2. **ROUTES → ROUTE_STOPS → STOPS** (M:N)
   - Routes connect multiple stops in sequence

3. **VEHICLES → VEHICLE_TYPES** (N:1)
   - Each vehicle belongs to one type

4. **TRIPS → ROUTES, VEHICLES, DRIVERS** (N:1)
   - Each trip is executed on one route by one vehicle and one driver

5. **TRIPS → RIDERSHIP** (1:N)
   - Each trip has multiple ridership records (per stop)

6. **FARE_STRUCTURE → TRANSACTIONS** (1:N)
   - Fare rules determine transaction amounts

---

## Table Descriptions

### ROUTES
Stores information about public transport routes.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| route_id | NUMBER | PK | Unique route identifier |
| route_name | VARCHAR2(100) | NOT NULL | Route name/number |
| route_type | VARCHAR2(20) | NOT NULL | Type (Bus/Train/Tram) |
| origin | VARCHAR2(100) | NOT NULL | Starting point |
| destination | VARCHAR2(100) | NOT NULL | End point |
| distance_km | NUMBER(6,2) | CHECK > 0 | Total route distance |
| status | VARCHAR2(20) | DEFAULT 'ACTIVE' | Route operational status |
| created_date | DATE | DEFAULT SYSDATE | Record creation date |

**Indexes:** PK on route_id, Index on route_name

---

### STOPS
Physical locations where vehicles pick up/drop off passengers.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| stop_id | NUMBER | PK | Unique stop identifier |
| stop_name | VARCHAR2(100) | NOT NULL, UNIQUE | Stop name |
| latitude | NUMBER(10,7) | NOT NULL | GPS latitude |
| longitude | NUMBER(10,7) | NOT NULL | GPS longitude |
| stop_type | VARCHAR2(20) | | Type (Terminal/Regular) |
| accessibility | CHAR(1) | DEFAULT 'Y' | Wheelchair accessible |
| created_date | DATE | DEFAULT SYSDATE | Record creation date |

**Indexes:** PK on stop_id, Unique on stop_name, Index on (latitude, longitude)

---

### ROUTE_STOPS
Junction table connecting routes to stops with sequence information.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| route_id | NUMBER | FK, PK | Reference to ROUTES |
| stop_id | NUMBER | FK, PK | Reference to STOPS |
| stop_sequence | NUMBER | PK | Order of stop on route |
| distance_from_start | NUMBER(6,2) | | Distance from first stop |
| avg_travel_time | NUMBER | | Avg minutes from prev stop |

**Indexes:** Composite PK on (route_id, stop_id, stop_sequence)

---

### VEHICLE_TYPES
Categories/types of vehicles in the fleet.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| type_id | NUMBER | PK | Unique type identifier |
| type_name | VARCHAR2(50) | NOT NULL, UNIQUE | Type name |
| capacity | NUMBER | NOT NULL | Passenger capacity |
| fuel_type | VARCHAR2(20) | | Fuel/power source |
| description | VARCHAR2(200) | | Additional details |

**Indexes:** PK on type_id

---

### VEHICLES
Individual vehicles in the fleet.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| vehicle_id | NUMBER | PK | Unique vehicle identifier |
| vehicle_number | VARCHAR2(20) | NOT NULL, UNIQUE | License/fleet number |
| type_id | NUMBER | FK | Reference to VEHICLE_TYPES |
| capacity | NUMBER | NOT NULL | Actual capacity |
| manufacture_year | NUMBER(4) | | Year manufactured |
| status | VARCHAR2(20) | DEFAULT 'ACTIVE' | Operational status |
| last_maintenance | DATE | | Last maintenance date |

**Indexes:** PK on vehicle_id, FK on type_id

---

### DRIVERS
Driver information and employment details.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| driver_id | NUMBER | PK | Unique driver identifier |
| first_name | VARCHAR2(50) | NOT NULL | Driver first name |
| last_name | VARCHAR2(50) | NOT NULL | Driver last name |
| license_number | VARCHAR2(30) | NOT NULL, UNIQUE | License number |
| hire_date | DATE | NOT NULL | Employment start date |
| status | VARCHAR2(20) | DEFAULT 'ACTIVE' | Employment status |
| phone | VARCHAR2(20) | | Contact number |

**Indexes:** PK on driver_id, Unique on license_number

---

### SCHEDULES
Planned departure and arrival times for routes.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| schedule_id | NUMBER | PK | Unique schedule identifier |
| route_id | NUMBER | FK | Reference to ROUTES |
| departure_time | TIMESTAMP | NOT NULL | Scheduled departure |
| arrival_time | TIMESTAMP | NOT NULL | Scheduled arrival |
| day_type | VARCHAR2(20) | NOT NULL | Weekday/Weekend/Holiday |
| frequency_minutes | NUMBER | | Service frequency |
| effective_date | DATE | NOT NULL | Schedule start date |
| end_date | DATE | | Schedule end date |

**Indexes:** PK on schedule_id, FK on route_id, Index on departure_time

---

### TRIPS
Actual trips executed by vehicles.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| trip_id | NUMBER | PK | Unique trip identifier |
| route_id | NUMBER | FK | Reference to ROUTES |
| vehicle_id | NUMBER | FK | Reference to VEHICLES |
| driver_id | NUMBER | FK | Reference to DRIVERS |
| schedule_id | NUMBER | FK | Reference to SCHEDULES |
| actual_departure | TIMESTAMP | NOT NULL | Actual departure time |
| actual_arrival | TIMESTAMP | | Actual arrival time |
| trip_date | DATE | NOT NULL | Date of trip |
| status | VARCHAR2(20) | DEFAULT 'SCHEDULED' | Trip status |
| delay_minutes | NUMBER | | Delay from schedule |

**Indexes:** PK on trip_id, FKs on all reference columns, Index on trip_date

---

### RIDERSHIP
Passenger boarding and alighting data per trip and stop.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| ridership_id | NUMBER | PK | Unique record identifier |
| trip_id | NUMBER | FK | Reference to TRIPS |
| stop_id | NUMBER | FK | Reference to STOPS |
| boarding_count | NUMBER | DEFAULT 0 | Passengers boarding |
| alighting_count | NUMBER | DEFAULT 0 | Passengers alighting |
| timestamp | TIMESTAMP | NOT NULL | Recording time |
| occupancy_after | NUMBER | | Total passengers after stop |
| recorded_by | VARCHAR2(50) | | Data source/method |

**Indexes:** PK on ridership_id, FKs on trip_id and stop_id, Index on timestamp

---

### FARE_STRUCTURE
Pricing rules for different route segments and passenger types.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| fare_id | NUMBER | PK | Unique fare identifier |
| route_id | NUMBER | FK | Reference to ROUTES |
| passenger_type | VARCHAR2(30) | NOT NULL | Adult/Student/Senior |
| fare_amount | NUMBER(6,2) | NOT NULL | Fare price |
| distance_based | CHAR(1) | DEFAULT 'N' | Distance-based pricing |
| effective_date | DATE | NOT NULL | Fare start date |
| end_date | DATE | | Fare end date |

**Indexes:** PK on fare_id, FK on route_id

---

### TRANSACTIONS
Financial transactions for ticket purchases.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| transaction_id | NUMBER | PK | Unique transaction ID |
| trip_id | NUMBER | FK | Reference to TRIPS |
| fare_id | NUMBER | FK | Reference to FARE_STRUCTURE |
| transaction_time | TIMESTAMP | NOT NULL | Purchase timestamp |
| payment_method | VARCHAR2(20) | NOT NULL | Cash/Card/Mobile |
| amount | NUMBER(8,2) | NOT NULL | Transaction amount |
| passenger_count | NUMBER | DEFAULT 1 | Number of passengers |

**Indexes:** PK on transaction_id, FKs on trip_id and fare_id, Index on transaction_time

---

### AUDIT_LOG
Comprehensive audit trail for all critical table changes.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| audit_id | NUMBER | PK | Unique audit record ID |
| table_name | VARCHAR2(50) | NOT NULL | Table modified |
| operation_type | VARCHAR2(10) | NOT NULL | INSERT/UPDATE/DELETE |
| record_id | NUMBER | | Primary key of modified record |
| old_values | CLOB | | Previous data (JSON) |
| new_values | CLOB | | New data (JSON) |
| modified_by | VARCHAR2(50) | NOT NULL | User who made change |
| modification_date | TIMESTAMP | DEFAULT SYSTIMESTAMP | Change timestamp |
| session_info | VARCHAR2(200) | | Session details |

**Indexes:** PK on audit_id, Index on table_name, Index on modification_date

---

## PL/SQL Components

### Stored Procedures

1. **CALCULATE_PEAK_HOURS**
   - Analyzes ridership data to identify peak hours for each route
   - Parameters: route_id, date_range
   - Returns: Peak hour windows with average ridership

2. **GENERATE_ROUTE_REPORT**
   - Creates comprehensive route performance report
   - Parameters: route_id, start_date, end_date
   - Output: Efficiency metrics, revenue, ridership trends

3. **OPTIMIZE_SCHEDULE**
   - Suggests schedule adjustments based on demand patterns
   - Parameters: route_id, optimization_criteria
   - Returns: Recommended departure times and frequencies

4. **LOAD_RIDERSHIP_DATA**
   - Batch loads ridership data with validation
   - Parameters: data_file, validation_mode
   - Handles: Error logging and rollback

### Functions

1. **GET_ROUTE_EFFICIENCY**
   - Calculates efficiency score for a route
   - Parameters: route_id, date
   - Returns: Efficiency percentage (0-100)

2. **CALCULATE_OCCUPANCY_RATE**
   - Computes average occupancy rate
   - Parameters: trip_id or route_id
   - Returns: Occupancy percentage

3. **PREDICT_DEMAND**
   - Simple forecasting based on historical patterns
   - Parameters: route_id, target_date, time_of_day
   - Returns: Predicted passenger count

4. **GET_REVENUE_PER_KM**
   - Calculates revenue efficiency per kilometer
   - Parameters: route_id, date_range
   - Returns: Revenue per km value

### Triggers

1. **TRG_AUDIT_ROUTES**
   - Logs all changes to ROUTES table
   - Type: AFTER INSERT/UPDATE/DELETE

2. **TRG_AUDIT_TRIPS**
   - Logs trip modifications
   - Type: AFTER INSERT/UPDATE/DELETE

3. **TRG_VALIDATE_RIDERSHIP**
   - Validates ridership counts against vehicle capacity
   - Type: BEFORE INSERT/UPDATE

4. **TRG_UPDATE_TRIP_STATUS**
   - Automatically updates trip status based on times
   - Type: BEFORE UPDATE

5. **TRG_CALCULATE_DELAY**
   - Calculates delay_minutes when actual times are recorded
   - Type: BEFORE INSERT/UPDATE on TRIPS

### Packages

1. **PKG_ANALYTICS**
   - Groups all analytical functions and procedures
   - Includes: Peak hour analysis, trend detection, forecasting

2. **PKG_REPORTING**
   - Report generation utilities
   - Includes: Route reports, driver reports, financial summaries

3. **PKG_DATA_VALIDATION**
   - Data quality checks and validation rules
   - Includes: Constraint validation, data cleansing

### Views

1. **VW_ROUTE_PERFORMANCE**
   - Aggregated route metrics (ridership, revenue, efficiency)

2. **VW_PEAK_HOURS_SUMMARY**
   - Peak hours across all routes

3. **VW_VEHICLE_UTILIZATION**
   - Vehicle usage statistics

4. **VW_DAILY_RIDERSHIP**
   - Daily ridership aggregated by route

5. **VW_REVENUE_ANALYSIS**
   - Revenue breakdowns by route, time, passenger type

### Materialized Views

1. **MV_MONTHLY_RIDERSHIP**
   - Pre-aggregated monthly ridership data
   - Refresh: Daily

2. **MV_ROUTE_STATISTICS**
   - Route-level statistics cache
   - Refresh: Hourly

---

## Data Flow

### Ridership Data Collection Flow

```
┌──────────────┐
│ Data Sources │ (Manual count, Automated sensors, Mobile app)
└──────┬───────┘
       │
       ▼
┌──────────────┐
│ RIDERSHIP    │ ← Trigger validates capacity
│   Table      │
└──────┬───────┘
       │
       ▼
┌──────────────┐
│  Analytics   │ ← Procedures process data
│  Procedures  │
└──────┬───────┘
       │
       ▼
┌──────────────┐
│Materialized  │ ← Aggregated results
│   Views      │
└──────┬───────┘
       │
       ▼
┌──────────────┐
│   Reports &  │ ← Business intelligence
│  Dashboards  │
└──────────────┘
```

### Transaction Processing Flow

```
Passenger Purchase → TRANSACTIONS table → FARE_STRUCTURE lookup
                                     ↓
                              Update revenue metrics
                                     ↓
                              Trigger audit log
```

---

## Security Architecture

### Access Control

- **Schema Owner:** Full DDL and DML privileges
- **Application User:** Execute privileges on procedures/packages only
- **Read-Only User:** SELECT privileges on views only
- **Audit User:** SELECT on audit tables only

### Data Protection

- **Encryption:** Sensitive data (driver info, payment details) encrypted at rest
- **Audit Trail:** All modifications logged with user and timestamp
- **Constraints:** Extensive CHECK constraints ensure data validity
- **Validation:** Triggers enforce business rules before data commits

### Backup Strategy

- **Daily backups:** Full database backup
- **Transaction logs:** Continuous archiving
- **Retention:** 90 days for operational data, 7 years for audit logs

---

## Performance Considerations

### Indexing Strategy

- Primary keys on all tables
- Foreign keys indexed for join performance
- Date columns indexed for time-based queries
- Composite indexes on frequently queried column combinations

### Optimization Techniques

- **Materialized views:** Pre-computed aggregations
- **Partitioning:** Large tables (RIDERSHIP, TRANSACTIONS) partitioned by date
- **Query hints:** Strategic use in complex analytical queries
- **Statistics:** Regular statistics gathering for optimizer

### Scalability

- Schema supports millions of ridership records
- Archival strategy for historical data (> 2 years)
- Partition pruning for efficient historical queries

---

## Monitoring 

### Oracle Enterprise Manager (OEM)

- Real-time performance monitoring
- Space management and growth trends
- Alert configuration for critical issues
- SQL performance analysis

---

## Integration Points

### Future Integration Possibilities

- **Real-time GPS:** Vehicle location tracking
- **Weather API:** Correlation analysis with ridership
- **Mobile Apps:** Passenger feedback and real-time updates
- **Payment Systems:** Automated fare collection integration
- **BI Tools:** Tableau/Power BI for advanced visualizations

