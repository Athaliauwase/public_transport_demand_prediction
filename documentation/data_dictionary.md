# Data Dictionary
## Public Transport Demand Prediction System

---

## Document Information

**Project:** Public Transport Demand Prediction  
**Version:** 1.0  
**Last Updated:** [Date]  
**Database:** Oracle 19c+

---

## Table of Contents

1. [Overview](#overview)
2. [Naming Conventions](#naming-conventions)
3. [Data Tables](#data-tables)
4. [Relationships Summary](#relationships-summary)
5. [Constraints Reference](#constraints-reference)
6. [Index Reference](#index-reference)

---

## Overview

This data dictionary provides comprehensive documentation for all database objects in the Public Transport Demand Prediction system. It includes detailed specifications for tables, columns, constraints, indexes, and relationships.

### Database Statistics

- **Total Tables:** 12
- **Total Columns:** ~90
- **Total Constraints:** ~50
- **Total Indexes:** ~25
- **Foreign Key Relationships:** 15

---

## Naming Conventions

### Tables
- Uppercase, plural nouns (e.g., ROUTES, VEHICLES)
- Junction tables use underscore notation (e.g., ROUTE_STOPS)

### Columns
- Lowercase with underscores (e.g., route_id, departure_time)
- Primary keys: {table_name_singular}_id
- Foreign keys: match referenced column name
- Date columns: suffix with _date or _time
- Boolean flags: prefix with is_ or has_

### Constraints
- Primary Key: PK_{TABLE_NAME}
- Foreign Key: FK_{TABLE}_{REFERENCED_TABLE}
- Check: CHK_{TABLE}_{COLUMN}
- Unique: UK_{TABLE}_{COLUMN}

### Indexes
- Primary Key Index: PK_{TABLE_NAME}
- Foreign Key Index: IDX_{TABLE}_{COLUMN}
- Composite Index: IDX_{TABLE}_{COL1}_{COL2}

---

## Data Tables

---

### 1. ROUTES

**Description:** Master table storing all public transport routes with their characteristics.

**Business Purpose:** Defines the available transportation routes, their types, and operational status. Critical for route planning and analysis.

| Column Name | Data Type | Length | Nullable | Default | Description |
|-------------|-----------|--------|----------|---------|-------------|
| route_id | NUMBER | 10 | NO | - | Unique identifier for each route (Primary Key) |
| route_name | VARCHAR2 | 100 | NO | - | Display name/number of the route (e.g., "Route 101", "Red Line") |
| route_type | VARCHAR2 | 20 | NO | - | Type of transport (Bus, Train, Tram, Metro) |
| origin | VARCHAR2 | 100 | NO | - | Starting location/terminal of the route |
| destination | VARCHAR2 | 100 | NO | - | End location/terminal of the route |
| distance_km | NUMBER | 6,2 | NO | - | Total route distance in kilometers |
| status | VARCHAR2 | 20 | NO | 'ACTIVE' | Operational status (ACTIVE, INACTIVE, MAINTENANCE) |
| created_date | DATE | - | NO | SYSDATE | Timestamp when route was added to system |

**Constraints:**
- PK_ROUTES: Primary Key on route_id
- CHK_ROUTES_DISTANCE: CHECK (distance_km > 0)
- CHK_ROUTES_STATUS: CHECK (status IN ('ACTIVE', 'INACTIVE', 'MAINTENANCE'))
- CHK_ROUTES_TYPE: CHECK (route_type IN ('Bus', 'Train', 'Tram', 'Metro'))

**Indexes:**
- PK_ROUTES (route_id) - UNIQUE
- IDX_ROUTES_NAME (route_name)
- IDX_ROUTES_TYPE (route_type)

**Sample Data:**
```
route_id | route_name | route_type | origin          | destination     | distance_km
---------|------------|------------|-----------------|-----------------|------------
1        | Route 101  | Bus        | Central Station | Airport         | 25.50
2        | Red Line   | Metro      | North Terminal  | South Terminal  | 18.30
```

---

### 2. STOPS

**Description:** Physical locations where vehicles pick up and drop off passengers.

**Business Purpose:** Represents all stops/stations in the transport network. Essential for routing, passenger boarding analysis, and accessibility planning.

| Column Name | Data Type | Length | Nullable | Default | Description |
|-------------|-----------|--------|----------|---------|-------------|
| stop_id | NUMBER | 10 | NO | - | Unique identifier for each stop (Primary Key) |
| stop_name | VARCHAR2 | 100 | NO | - | Name of the stop/station |
| latitude | NUMBER | 10,7 | NO | - | GPS latitude coordinate (-90 to 90) |
| longitude | NUMBER | 10,7 | NO | - | GPS longitude coordinate (-180 to 180) |
| stop_type | VARCHAR2 | 20 | YES | 'REGULAR' | Classification (TERMINAL, REGULAR, EXPRESS) |
| accessibility | CHAR | 1 | NO | 'Y' | Wheelchair accessible (Y/N) |
| created_date | DATE | - | NO | SYSDATE | Timestamp when stop was added |

**Constraints:**
- PK_STOPS: Primary Key on stop_id
- UK_STOPS_NAME: UNIQUE (stop_name)
- CHK_STOPS_LAT: CHECK (latitude BETWEEN -90 AND 90)
- CHK_STOPS_LON: CHECK (longitude BETWEEN -180 AND 180)
- CHK_STOPS_ACCESS: CHECK (accessibility IN ('Y', 'N'))

**Indexes:**
- PK_STOPS (stop_id) - UNIQUE
- UK_STOPS_NAME (stop_name) - UNIQUE
- IDX_STOPS_COORDS (latitude, longitude)

**Sample Data:**
```
stop_id | stop_name        | latitude  | longitude  | accessibility
--------|------------------|-----------|------------|---------------
1       | Central Station  | -1.9536   | 30.0606    | Y
2       | Market Square    | -1.9556   | 30.0626    | Y
```

---

### 3. ROUTE_STOPS

**Description:** Junction table connecting routes to their stops in sequence.

**Business Purpose:** Defines the path each route takes through various stops, including the order and distances. Critical for trip planning and travel time estimation.

| Column Name | Data Type | Length | Nullable | Default | Description |
|-------------|-----------|--------|----------|---------|-------------|
| route_id | NUMBER | 10 | NO | - | Reference to ROUTES table (Composite PK, FK) |
| stop_id | NUMBER | 10 | NO | - | Reference to STOPS table (Composite PK, FK) |
| stop_sequence | NUMBER | 3 | NO | - | Order of stop on route (1, 2, 3...) |
| distance_from_start | NUMBER | 6,2 | YES | - | Cumulative distance in km from first stop |
| avg_travel_time | NUMBER | 5 | YES | - | Average minutes to reach from previous stop |

**Constraints:**
- PK_ROUTE_STOPS: Primary Key on (route_id, stop_id, stop_sequence)
- FK_ROUTE_STOPS_ROUTE: Foreign Key route_id REFERENCES ROUTES(route_id)
- FK_ROUTE_STOPS_STOP: Foreign Key stop_id REFERENCES STOPS(stop_id)
- CHK_ROUTE_STOPS_SEQ: CHECK (stop_sequence > 0)
- CHK_ROUTE_STOPS_DIST: CHECK (distance_from_start >= 0)

**Indexes:**
- PK_ROUTE_STOPS (route_id, stop_id, stop_sequence) - UNIQUE
- IDX_ROUTE_STOPS_ROUTE (route_id)
- IDX_ROUTE_STOPS_STOP (stop_id)

**Sample Data:**
```
route_id | stop_id | stop_sequence | distance_from_start | avg_travel_time
---------|---------|---------------|--------------------|-----------------
1        | 1       | 1             | 0.00               | 0
1        | 2       | 2             | 3.50               | 8
1        | 3       | 3             | 7.20               | 10
```

---

### 4. VEHICLE_TYPES

**Description:** Categories and specifications of vehicles in the fleet.

**Business Purpose:** Defines vehicle classifications with their capacities and characteristics. Used for capacity planning and fleet management.

| Column Name | Data Type | Length | Nullable | Default | Description |
|-------------|-----------|--------|----------|---------|-------------|
| type_id | NUMBER | 5 | NO | - | Unique identifier for vehicle type (Primary Key) |
| type_name | VARCHAR2 | 50 | NO | - | Name of vehicle type (e.g., "Standard Bus", "Articulated Bus") |
| capacity | NUMBER | 4 | NO | - | Maximum passenger capacity |
| fuel_type | VARCHAR2 | 20 | YES | - | Fuel/power source (Diesel, Electric, Hybrid, CNG) |
| description | VARCHAR2 | 200 | YES | - | Additional specifications and details |

**Constraints:**
- PK_VEHICLE_TYPES: Primary Key on type_id
- UK_VEHICLE_TYPES_NAME: UNIQUE (type_name)
- CHK_VEHICLE_TYPES_CAP: CHECK (capacity > 0)

**Indexes:**
- PK_VEHICLE_TYPES (type_id) - UNIQUE
- UK_VEHICLE_TYPES_NAME (type_name) - UNIQUE

**Sample Data:**
```
type_id | type_name         | capacity | fuel_type | description
--------|-------------------|----------|-----------|---------------------------
1       | Standard Bus      | 45       | Diesel    | Regular city bus
2       | Articulated Bus   | 80       | Hybrid    | Extended capacity bus
3       | Metro Train       | 200      | Electric  | 4-car metro configuration
```

---

### 5. VEHICLES

**Description:** Individual vehicles in the transport fleet.

**Business Purpose:** Tracks each vehicle's specifications, maintenance status, and operational availability. Essential for fleet management and maintenance scheduling.

| Column Name | Data Type | Length | Nullable | Default | Description |
|-------------|-----------|--------|----------|---------|-------------|
| vehicle_id | NUMBER | 10 | NO | - | Unique identifier for each vehicle (Primary Key) |
| vehicle_number | VARCHAR2 | 20 | NO | - | License plate or fleet number |
| type_id | NUMBER | 5 | NO | - | Reference to VEHICLE_TYPES (Foreign Key) |
| capacity | NUMBER | 4 | NO | - | Actual passenger capacity (may differ from type) |
| manufacture_year | NUMBER | 4 | YES | - | Year vehicle was manufactured |
| status | VARCHAR2 | 20 | NO | 'ACTIVE' | Current status (ACTIVE, MAINTENANCE, RETIRED) |
| last_maintenance | DATE | - | YES | - | Date of most recent maintenance |

**Constraints:**
- PK_VEHICLES: Primary Key on vehicle_id
- UK_VEHICLES_NUMBER: UNIQUE (vehicle_number)
- FK_VEHICLES_TYPE: Foreign Key type_id REFERENCES VEHICLE_TYPES(type_id)
- CHK_VEHICLES_CAPACITY: CHECK (capacity > 0)
- CHK_VEHICLES_STATUS: CHECK (status IN ('ACTIVE', 'MAINTENANCE', 'RETIRED'))
- CHK_VEHICLES_YEAR: CHECK (manufacture_year BETWEEN 1990 AND 2030)

**Indexes:**
- PK_VEHICLES (vehicle_id) - UNIQUE
- UK_VEHICLES_NUMBER (vehicle_number) - UNIQUE
- IDX_VEHICLES_TYPE (type_id)
- IDX_VEHICLES_STATUS (status)

**Sample Data:**
```
vehicle_id | vehicle_number | type_id | capacity | status | last_maintenance
-----------|----------------|---------|----------|--------|------------------
1          | BUS-1001       | 1       | 45       | ACTIVE | 2024-12-01
2          | BUS-1002       | 1       | 45       | ACTIVE | 2024-11-15
```

---

### 6. DRIVERS

**Description:** Information about drivers operating the vehicles.

**Business Purpose:** Maintains driver records, licensing information, and employment status. Used for trip assignment and compliance tracking.

| Column Name | Data Type | Length | Nullable | Default | Description |
|-------------|-----------|--------|----------|---------|-------------|
| driver_id | NUMBER | 10 | NO | - | Unique identifier for each driver (Primary Key) |
| first_name | VARCHAR2 | 50 | NO | - | Driver's first name |
| last_name | VARCHAR2 | 50 | NO | - | Driver's last name |
| license_number | VARCHAR2 | 30 | NO | - | Commercial driver's license number |
| hire_date | DATE | - | NO | - | Date driver was hired |
| status | VARCHAR2 | 20 | NO | 'ACTIVE' | Employment status (ACTIVE, ON_LEAVE, TERMINATED) |
| phone | VARCHAR2 | 20 | YES | - | Contact phone number |

**Constraints:**
- PK_DRIVERS: Primary Key on driver_id
- UK_DRIVERS_LICENSE: UNIQUE (license_number)
- CHK_DRIVERS_STATUS: CHECK (status IN ('ACTIVE', 'ON_LEAVE', 'TERMINATED'))

**Indexes:**
- PK_DRIVERS (driver_id) - UNIQUE
- UK_DRIVERS_LICENSE (license_number) - UNIQUE
- IDX_DRIVERS_NAME (last_name, first_name)

**Sample Data:**
```
driver_id | first_name | last_name | license_number | hire_date  | status
----------|------------|-----------|----------------|------------|--------
1         | John       | Doe       | CDL-123456     | 2020-01-15 | ACTIVE
2         | Jane       | Smith     | CDL-234567     | 2021-03-20 | ACTIVE
```

---

### 7. SCHEDULES

**Description:** Planned departure and arrival times for routes.

**Business Purpose:** Defines the timetable for route operations. Used for planning, performance comparison (scheduled vs actual), and passenger information.

| Column Name | Data Type | Length | Nullable | Default | Description |
|-------------|-----------|--------|----------|---------|-------------|
| schedule_id | NUMBER | 10 | NO | - | Unique identifier for schedule entry (Primary Key) |
| route_id | NUMBER | 10 | NO | - | Reference to ROUTES table (Foreign Key) |
| departure_time | TIMESTAMP | - | NO | - | Scheduled departure time |
| arrival_time | TIMESTAMP | - | NO | - | Scheduled arrival time |
| day_type | VARCHAR2 | 20 | NO | - | Day category (WEEKDAY, WEEKEND, HOLIDAY) |
| frequency_minutes | NUMBER | 3 | YES | - | Service frequency in minutes |
| effective_date | DATE | - | NO | - | When this schedule becomes active |
| end_date | DATE | - | YES | - | When this schedule expires (NULL if current) |

**Constraints:**
- PK_SCHEDULES: Primary Key on schedule_id
- FK_SCHEDULES_ROUTE: Foreign Key route_id REFERENCES ROUTES(route_id)
- CHK_SCHEDULES_DAYTYPE: CHECK (day_type IN ('WEEKDAY', 'WEEKEND', 'HOLIDAY'))
- CHK_SCHEDULES_TIMES: CHECK (arrival_time > departure_time)
- CHK_SCHEDULES_FREQ: CHECK (frequency_minutes > 0)

**Indexes:**
- PK_SCHEDULES (schedule_id) - UNIQUE
- IDX_SCHEDULES_ROUTE (route_id)
- IDX_SCHEDULES_DEPARTURE (departure_time)
- IDX_SCHEDULES_EFFECTIVE (effective_date)

**Sample Data:**
```
schedule_id | route_id | departure_time      | day_type | frequency_minutes
------------|----------|---------------------|----------|-------------------
1           | 1        | 2024-12-24 06:00:00 | WEEKDAY  | 15
2           | 1        | 2024-12-24 06:15:00 | WEEKDAY  | 15
```

---

### 8. TRIPS

**Description:** Actual trips executed by vehicles on routes.

**Business Purpose:** Records every trip instance with actual timing and assignment data. Core table for operational analysis, delay tracking, and performance metrics.

| Column Name | Data Type | Length | Nullable | Default | Description |
|-------------|-----------|--------|----------|---------|-------------|
| trip_id | NUMBER | 15 | NO | - | Unique identifier for each trip (Primary Key) |
| route_id | NUMBER | 10 | NO | - | Reference to ROUTES (Foreign Key) |
| vehicle_id | NUMBER | 10 | NO | - | Reference to VEHICLES (Foreign Key) |
| driver_id | NUMBER | 10 | NO | - | Reference to DRIVERS (Foreign Key) |
| schedule_id | NUMBER | 10 | YES | - | Reference to SCHEDULES (Foreign Key) |
| actual_departure | TIMESTAMP | - | NO | - | Actual departure time recorded |
| actual_arrival | TIMESTAMP | - | YES | - | Actual arrival time (NULL if in progress) |
| trip_date | DATE | - | NO | - | Date of the trip |
| status | VARCHAR2 | 20 | NO | 'SCHEDULED' | Trip status (SCHEDULED, IN_PROGRESS, COMPLETED, CANCELLED) |
| delay_minutes | NUMBER | 5 | YES | - | Delay from scheduled time (negative if early) |

**Constraints:**
- PK_TRIPS: Primary Key on trip_id
- FK_TRIPS_ROUTE: Foreign Key route_id REFERENCES ROUTES(route_id)
- FK_TRIPS_VEHICLE: Foreign Key vehicle_id REFERENCES VEHICLES(vehicle_id)
- FK_TRIPS_DRIVER: Foreign Key driver_id REFERENCES DRIVERS(driver_id)
- FK_TRIPS_SCHEDULE: Foreign Key schedule_id REFERENCES SCHEDULES(schedule_id)
- CHK_TRIPS_STATUS: CHECK (status IN ('SCHEDULED', 'IN_PROGRESS', 'COMPLETED', 'CANCELLED'))

**Indexes:**
- PK_TRIPS (trip_id) - UNIQUE
- IDX_TRIPS_ROUTE (route_id)
- IDX_TRIPS_VEHICLE (vehicle_id)
- IDX_TRIPS_DRIVER (driver_id)
- IDX_TRIPS_DATE (trip_date)
- IDX_TRIPS_STATUS (status)

**Sample Data:**
```
trip_id | route_id | vehicle_id | driver_id | actual_departure    | status    | delay_minutes
--------|----------|------------|-----------|---------------------|-----------|---------------
1       | 1        | 1          | 1         | 2024-12-24 06:02:00 | COMPLETED | 2
2       | 1        | 2          | 2         | 2024-12-24 06:15:00 | COMPLETED | 0
```

---

### 9. RIDERSHIP

**Description:** Passenger boarding and alighting data for each trip at each stop.

**Business Purpose:** Captures detailed ridership data at the stop level. Critical for demand analysis, peak hour identification, and route optimization decisions.

| Column Name | Data Type | Length | Nullable | Default | Description |
|-------------|-----------|--------|----------|---------|-------------|
| ridership_id | NUMBER | 15 | NO | - | Unique identifier for ridership record (Primary Key) |
| trip_id | NUMBER | 15 | NO | - | Reference to TRIPS (Foreign Key) |
| stop_id | NUMBER | 10 | NO | - | Reference to STOPS (Foreign Key) |
| boarding_count | NUMBER | 5 | NO | 0 | Number of passengers boarding at this stop |
| alighting_count | NUMBER | 5 | NO | 0 | Number of passengers alighting at this stop |
| timestamp | TIMESTAMP | - | NO | - | Time when count was recorded |
| occupancy_after | NUMBER | 5 | YES | - | Total passengers on vehicle after this stop |
| recorded_by | VARCHAR2 | 50 | YES | - | Data source (MANUAL, SENSOR, APP) |

**Constraints:**
- PK_RIDERSHIP: Primary Key on ridership_id
- FK_RIDERSHIP_TRIP: Foreign Key trip_id REFERENCES TRIPS(trip_id)
- FK_RIDERSHIP_STOP: Foreign Key stop_id REFERENCES STOPS(stop_id)
- CHK_RIDERSHIP_BOARDING: CHECK (boarding_count >= 0)
- CHK_RIDERSHIP_ALIGHTING: CHECK (alighting_count >= 0)
- CHK_RIDERSHIP_OCCUPANCY: CHECK (occupancy_after >= 0)

**Indexes:**
- PK_RIDERSHIP (ridership_id) - UNIQUE
- IDX_RIDERSHIP_TRIP (trip_id)
- IDX_RIDERSHIP_STOP (stop_id)
- IDX_RIDERSHIP_TIME (timestamp)

**Sample Data:**
```
ridership_id | trip_id | stop_id | boarding_count | alighting_count | occupancy_after
-------------|---------|---------|----------------|-----------------|----------------
1            | 1       | 1       | 25             | 0               | 25
2            | 1       | 2       | 12             | 5               | 32
3            | 1       | 3       | 8              | 15              | 25
```

---

### 10. FARE_STRUCTURE

**Description:** Pricing rules for different routes and passenger categories.

**Business Purpose:** Defines fare amounts based on routes and passenger types. Used for revenue calculation and fare policy management.

| Column Name | Data Type | Length | Nullable | Default | Description |
|-------------|-----------|--------|----------|---------|-------------|
| fare_id | NUMBER | 10 | NO | - | Unique identifier for fare rule (Primary Key) |
| route_id | NUMBER | 10 | NO | - | Reference to ROUTES (Foreign Key) |
| passenger_type | VARCHAR2 | 30 | NO | - | Category (ADULT, STUDENT, SENIOR, CHILD) |
| fare_amount | NUMBER | 6,2 | NO | - | Fare price in local currency |
| distance_based | CHAR | 1 | NO | 'N' | Whether fare varies by distance (Y/N) |
| effective_date | DATE | - | NO | - | When this fare becomes active |
| end_date | DATE | - | YES | - | When this fare expires (NULL if current) |

**Constraints:**
- PK_FARE_STRUCTURE: Primary Key on fare_id
- FK_FARE_ROUTE: Foreign Key route_id REFERENCES ROUTES(route_id)
- CHK_FARE_PASSENGER: CHECK (passenger_type IN ('ADULT', 'STUDENT', 'SENIOR', 'CHILD'))
- CHK_FARE_AMOUNT: CHECK (fare_amount >= 0)
- CHK_FARE_DISTANCE: CHECK (distance_based IN ('Y', 'N'))

**Indexes:**
- PK_FARE_STRUCTURE (fare_id) - UNIQUE
- IDX_FARE_ROUTE (route_id)
- IDX_FARE_EFFECTIVE (effective_date)

**Sample Data:**
```
fare_id | route_id | passenger_type | fare_amount | distance_based | effective_date
--------|----------|----------------|-------------|----------------|----------------
1       | 1        | ADULT          | 500.00      | N              | 2024-01-01
2       | 1        | STUDENT        | 300.00      | N              | 2024-01-01
3       | 1        | SENIOR         | 250.00      | N              | 2024-01-01
```

---

### 11. TRANSACTIONS

**Description:** Financial transactions for ticket purchases and payments.

**Business Purpose:** Records all revenue-generating transactions. Essential for financial reporting, revenue analysis, and payment method tracking.

| Column Name | Data Type | Length | Nullable | Default | Description |
|-------------|-----------|--------|----------|---------|-------------|
| transaction_id | NUMBER | 15 | NO | - | Unique identifier for transaction (Primary Key) |
| trip_id | NUMBER | 15 | YES | - | Reference to TRIPS (Foreign Key, nullable for passes) |
| fare_id | NUMBER | 10 | NO | - | Reference to FARE_STRUCTURE (Foreign Key) |
| transaction_time | TIMESTAMP | - | NO | - | When payment was made |
| payment_method | VARCHAR2 | 20 | NO | - | Payment type (CASH, CARD, MOBILE, PASS) |
| amount | NUMBER | 8,2 | NO | - | Transaction amount in local currency |
| passenger_count | NUMBER | 2 | NO | 1 | Number of passengers for this transaction |

**Constraints:**
- PK_TRANSACTIONS: Primary Key on transaction_id
- FK_TRANS_TRIP: Foreign Key trip_id REFERENCES TRIPS(trip_id)
- FK_TRANS_FARE: Foreign Key fare_id REFERENCES FARE_STRUCTURE(fare_id)
- CHK_TRANS_PAYMENT: CHECK (payment_method IN ('CASH', 'CARD', 'MOBILE', 'PASS'))
- CHK_TRANS_AMOUNT: CHECK (amount >= 0)
- CHK_TRANS_COUNT: CHECK (passenger_count > 0)

**Indexes:**
- PK_TRANSACTIONS (transaction_id) - UNIQUE
- IDX_TRANS_TRIP (trip_id)
- IDX_TRANS_FARE (fare_id)
- IDX_TRANS_TIME (transaction_time)
- IDX_TRANS_METHOD (payment_method)

**Sample Data:**
```
transaction_id | trip_id | fare_id | transaction_time    | payment_method | amount
---------------|---------|---------|---------------------|----------------|--------
1              | 1       | 1       | 2024-12-24 05:58:00 | CARD           | 500.00
2              | 1       | 2       | 2024-12-24 06:00:00 | MOBILE         | 300.00
```

---

### 12. AUDIT_LOG

**Description:** Comprehensive audit trail for all database changes.

**Business Purpose:** Maintains complete history of data modifications for compliance, troubleshooting, and security. Tracks who changed what and when.

| Column Name | Data Type | Length | Nullable | Default | Description |
|-------------|-----------|--------|----------|---------|-------------|
| audit_id | NUMBER | 15 | NO | - | Unique identifier for audit record (Primary Key) |
| table_name | VARCHAR2 | 50 | NO | - | Name of table that was modified |
| operation_type | VARCHAR2 | 10 | NO | - | Type of operation (INSERT, UPDATE, DELETE) |
| record_id | NUMBER | 15 | YES | - | Primary key value of affected record |
| old_values | CLOB | - | YES | - | Previous values in JSON format (for UPDATE/DELETE) |
| new_values | CLOB | - | YES | - | New values in JSON format (for INSERT/UPDATE) |
| modified_by | VARCHAR2 | 50 | NO | - | Username who made the change |
| modification_date | TIMESTAMP | - | NO | SYSTIMESTAMP | When change occurred |
| session_info | VARCHAR2 | 200 | YES | - | Session details (IP, program, etc.) |

**Constraints:**
- PK_AUDIT_LOG: Primary Key on audit_id
- CHK_AUDIT_OP: CHECK (operation_type IN ('INSERT', 'UPDATE', 'DELETE'))

**Indexes:**
- PK_AUDIT_LOG (audit_id) - UNIQUE
- IDX_AUDIT_TABLE (table_name)
- IDX_AUDIT_DATE (modification_date)
- IDX_AUDIT_USER (modified_by)

**Sample Data:**
```
audit_id | table_name | operation_type | record_id | modified_by | modification_date
---------|------------|----------------|-----------|-------------|--------------------
1        | ROUTES     | UPDATE         | 1         | admin       | 2024-12-24 10:30:00
2        | TRIPS      | INSERT         | 1         | system      | 2024-12-24 06:00:00
```

---

## Relationships Summary

### Parent-Child Relationships

```
ROUTES (1) ─────────< (N) SCHEDULES
ROUTES (1) ─────────< (N) ROUTE_STOPS >───────── (1) STOPS
ROUTES (1) ─────────< (N) TRIPS
ROUTES (1) ─────────< (N) FARE_STRUCTURE

VEHICLE_TYPES (1) ──< (N) VEHICLES
VEHICLES (1) ────────< (N) TRIPS

DRIVERS (1) ─────────< (N) TRIPS

SCHEDULES (1) ───────< (N) TRIPS

TRIPS (1) ───────────< (N) RIDERSHIP
TRIPS (1) ───────────< (N) TRANSACTIONS

STOPS (1) ───────────< (N) RIDERSHIP

FARE_STRUCTURE (1) ──< (N) TRANSACTIONS
```

### Cardinality Details

| Parent Table | Child Table | Relationship Type | Business Rule |
|--------------|-------------|-------------------|---------------|
| ROUTES | SCHEDULES | One-to-Many | One route has many scheduled times |
| ROUTES | TRIPS | One-to-Many | One route is used by many trips |
| ROUTES | ROUTE_STOPS | One-to-Many | One route visits many stops |
| ROUTES | FARE_STRUCTURE | One-to-Many | One route has multiple fare types |
| STOPS | ROUTE_STOPS | One-to-Many | One stop is on many routes |
| STOPS | RIDERSHIP | One-to-Many | One stop has many ridership records |
| VEHICLE_TYPES | VEHICLES | One-to-Many | One type includes many vehicles |
| VEHICLES | TRIPS | One-to-Many | One vehicle makes many trips |
| DRIVERS | TRIPS | One-to-Many | One driver operates many trips |
| SCHEDULES | TRIPS | One-to-Many | One schedule generates many trips |
| TRIPS | RIDERSHIP | One-to-Many | One trip has ridership at each stop |
| TRIPS | TRANSACTIONS | One-to-Many | One trip has many transactions |
| FARE_STRUCTURE | TRANSACTIONS | One-to-Many | One fare rule applies to many transactions |

---

## Constraints Reference

### Primary Key Constraints

| Table | Constraint Name | Column(s) |
|-------|----------------|-----------|
| ROUTES | PK_ROUTES | route_id |
| STOPS | PK_STOPS | stop_id |
| ROUTE_STOPS | PK_ROUTE_STOPS | route_id, stop_id, stop_sequence |
| VEHICLE_TYPES | PK_VEHICLE_TYPES | type_id |
| VEHICLES | PK_VEHICLES | vehicle_id |
| DRIVERS | PK_DRIVERS | driver_id |
| SCHEDULES | PK_SCHEDULES | schedule_id |
| TRIPS | PK_TRIPS | trip_id |
| RIDERSHIP | PK_RIDERSHIP | ridership_id |
| FARE_STRUCTURE | PK_FARE_STRUCTURE | fare_id |
| TRANSACTIONS | PK_TRANSACTIONS | transaction_id |
| AUDIT_LOG | PK_AUDIT_LOG | audit_id |
