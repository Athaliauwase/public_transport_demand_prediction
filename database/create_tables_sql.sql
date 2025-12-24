-- ============================================================================
-- Public Transport Demand Prediction System
-- Script: 01_create_tables.sql
-- Description: Creates all database tables for the transport system
-- Author: [Your Name]
-- Date: [Date]
-- ============================================================================

-- Set SQL*Plus formatting
SET ECHO ON
SET FEEDBACK ON
SET SERVEROUTPUT ON

PROMPT ========================================
PROMPT Creating Public Transport Database Tables
PROMPT ========================================

-- ============================================================================
-- 1. ROUTES TABLE
-- Description: Master table for transport routes
-- ============================================================================
PROMPT Creating ROUTES table...

CREATE TABLE routes (
    route_id            NUMBER(10) PRIMARY KEY,
    route_name          VARCHAR2(100) NOT NULL,
    route_type          VARCHAR2(20) NOT NULL,
    origin              VARCHAR2(100) NOT NULL,
    destination         VARCHAR2(100) NOT NULL,
    distance_km         NUMBER(6,2) NOT NULL,
    status              VARCHAR2(20) DEFAULT 'ACTIVE' NOT NULL,
    created_date        DATE DEFAULT SYSDATE NOT NULL,
    CONSTRAINT chk_routes_distance CHECK (distance_km > 0),
    CONSTRAINT chk_routes_status CHECK (status IN ('ACTIVE', 'INACTIVE', 'MAINTENANCE')),
    CONSTRAINT chk_routes_type CHECK (route_type IN ('Bus', 'Train', 'Tram', 'Metro'))
);

CREATE INDEX idx_routes_name ON routes(route_name);
CREATE INDEX idx_routes_type ON routes(route_type);

COMMENT ON TABLE routes IS 'Master table storing all public transport routes';
COMMENT ON COLUMN routes.route_id IS 'Unique identifier for each route';
COMMENT ON COLUMN routes.distance_km IS 'Total route distance in kilometers';

-- ============================================================================
-- 2. STOPS TABLE
-- Description: Physical locations for passenger boarding/alighting
-- ============================================================================
PROMPT Creating STOPS table...

CREATE TABLE stops (
    stop_id             NUMBER(10) PRIMARY KEY,
    stop_name           VARCHAR2(100) NOT NULL UNIQUE,
    latitude            NUMBER(10,7) NOT NULL,
    longitude           NUMBER(10,7) NOT NULL,
    stop_type           VARCHAR2(20) DEFAULT 'REGULAR',
    accessibility       CHAR(1) DEFAULT 'Y' NOT NULL,
    created_date        DATE DEFAULT SYSDATE NOT NULL,
    CONSTRAINT chk_stops_lat CHECK (latitude BETWEEN -90 AND 90),
    CONSTRAINT chk_stops_lon CHECK (longitude BETWEEN -180 AND 180),
    CONSTRAINT chk_stops_access CHECK (accessibility IN ('Y', 'N'))
);

CREATE INDEX idx_stops_coords ON stops(latitude, longitude);

COMMENT ON TABLE stops IS 'Physical stops/stations in the transport network';
COMMENT ON COLUMN stops.accessibility IS 'Wheelchair accessible (Y/N)';

-- ============================================================================
-- 3. ROUTE_STOPS TABLE
-- Description: Junction table connecting routes to stops with sequence
-- ============================================================================
PROMPT Creating ROUTE_STOPS table...

CREATE TABLE route_stops (
    route_id            NUMBER(10) NOT NULL,
    stop_id             NUMBER(10) NOT NULL,
    stop_sequence       NUMBER(3) NOT NULL,
    distance_from_start NUMBER(6,2),
    avg_travel_time     NUMBER(5),
    CONSTRAINT pk_route_stops PRIMARY KEY (route_id, stop_id, stop_sequence),
    CONSTRAINT fk_route_stops_route FOREIGN KEY (route_id) REFERENCES routes(route_id) ON DELETE CASCADE,
    CONSTRAINT fk_route_stops_stop FOREIGN KEY (stop_id) REFERENCES stops(stop_id) ON DELETE CASCADE,
    CONSTRAINT chk_route_stops_seq CHECK (stop_sequence > 0),
    CONSTRAINT chk_route_stops_dist CHECK (distance_from_start >= 0)
);

CREATE INDEX idx_route_stops_route ON route_stops(route_id);
CREATE INDEX idx_route_stops_stop ON route_stops(stop_id);

COMMENT ON TABLE route_stops IS 'Defines the path each route takes through stops';
COMMENT ON COLUMN route_stops.stop_sequence IS 'Order of stop on route (1,2,3...)';

-- ============================================================================
-- 4. VEHICLE_TYPES TABLE
-- Description: Categories and specifications of vehicles
-- ============================================================================
PROMPT Creating VEHICLE_TYPES table...

CREATE TABLE vehicle_types (
    type_id             NUMBER(5) PRIMARY KEY,
    type_name           VARCHAR2(50) NOT NULL UNIQUE,
    capacity            NUMBER(4) NOT NULL,
    fuel_type           VARCHAR2(20),
    description         VARCHAR2(200),
    CONSTRAINT chk_vehicle_types_cap CHECK (capacity > 0)
);

COMMENT ON TABLE vehicle_types IS 'Vehicle classifications with specifications';

-- ============================================================================
-- 5. VEHICLES TABLE
-- Description: Individual vehicles in the fleet
-- ============================================================================
PROMPT Creating VEHICLES table...

CREATE TABLE vehicles (
    vehicle_id          NUMBER(10) PRIMARY KEY,
    vehicle_number      VARCHAR2(20) NOT NULL UNIQUE,
    type_id             NUMBER(5) NOT NULL,
    capacity            NUMBER(4) NOT NULL,
    manufacture_year    NUMBER(4),
    status              VARCHAR2(20) DEFAULT 'ACTIVE' NOT NULL,
    last_maintenance    DATE,
    CONSTRAINT fk_vehicles_type FOREIGN KEY (type_id) REFERENCES vehicle_types(type_id),
    CONSTRAINT chk_vehicles_capacity CHECK (capacity > 0),
    CONSTRAINT chk_vehicles_status CHECK (status IN ('ACTIVE', 'MAINTENANCE', 'RETIRED')),
    CONSTRAINT chk_vehicles_year CHECK (manufacture_year BETWEEN 1990 AND 2030)
);

CREATE INDEX idx_vehicles_type ON vehicles(type_id);
CREATE INDEX idx_vehicles_status ON vehicles(status);

COMMENT ON TABLE vehicles IS 'Individual vehicles in the transport fleet';

-- ============================================================================
-- 6. DRIVERS TABLE
-- Description: Driver information and employment details
-- ============================================================================
PROMPT Creating DRIVERS table...

CREATE TABLE drivers (
    driver_id           NUMBER(10) PRIMARY KEY,
    first_name          VARCHAR2(50) NOT NULL,
    last_name           VARCHAR2(50) NOT NULL,
    license_number      VARCHAR2(30) NOT NULL UNIQUE,
    hire_date           DATE NOT NULL,
    status              VARCHAR2(20) DEFAULT 'ACTIVE' NOT NULL,
    phone               VARCHAR2(20),
    CONSTRAINT chk_drivers_status CHECK (status IN ('ACTIVE', 'ON_LEAVE', 'TERMINATED'))
);

CREATE INDEX idx_drivers_name ON drivers(last_name, first_name);

COMMENT ON TABLE drivers IS 'Driver employment and licensing information';

-- ============================================================================
-- 7. SCHEDULES TABLE
-- Description: Planned departure and arrival times
-- ============================================================================
PROMPT Creating SCHEDULES table...

CREATE TABLE schedules (
    schedule_id         NUMBER(10) PRIMARY KEY,
    route_id            NUMBER(10) NOT NULL,
    departure_time      TIMESTAMP NOT NULL,
    arrival_time        TIMESTAMP NOT NULL,
    day_type            VARCHAR2(20) NOT NULL,
    frequency_minutes   NUMBER(3),
    effective_date      DATE NOT NULL,
    end_date            DATE,
    CONSTRAINT fk_schedules_route FOREIGN KEY (route_id) REFERENCES routes(route_id) ON DELETE CASCADE,
    CONSTRAINT chk_schedules_daytype CHECK (day_type IN ('WEEKDAY', 'WEEKEND', 'HOLIDAY')),
    CONSTRAINT chk_schedules_times CHECK (arrival_time > departure_time),
    CONSTRAINT chk_schedules_freq CHECK (frequency_minutes > 0)
);

CREATE INDEX idx_schedules_route ON schedules(route_id);
CREATE INDEX idx_schedules_departure ON schedules(departure_time);
CREATE INDEX idx_schedules_effective ON schedules(effective_date);

COMMENT ON TABLE schedules IS 'Planned timetable for route operations';

-- ============================================================================
-- 8. TRIPS TABLE
-- Description: Actual trips executed by vehicles
-- ============================================================================
PROMPT Creating TRIPS table...

CREATE TABLE trips (
    trip_id             NUMBER(15) PRIMARY KEY,
    route_id            NUMBER(10) NOT NULL,
    vehicle_id          NUMBER(10) NOT NULL,
    driver_id           NUMBER(10) NOT NULL,
    schedule_id         NUMBER(10),
    actual_departure    TIMESTAMP NOT NULL,
    actual_arrival      TIMESTAMP,
    trip_date           DATE NOT NULL,
    status              VARCHAR2(20) DEFAULT 'SCHEDULED' NOT NULL,
    delay_minutes       NUMBER(5),
    CONSTRAINT fk_trips_route FOREIGN KEY (route_id) REFERENCES routes(route_id),
    CONSTRAINT fk_trips_vehicle FOREIGN KEY (vehicle_id) REFERENCES vehicles(vehicle_id),
    CONSTRAINT fk_trips_driver FOREIGN KEY (driver_id) REFERENCES drivers(driver_id),
    CONSTRAINT fk_trips_schedule FOREIGN KEY (schedule_id) REFERENCES schedules(schedule_id) ON DELETE SET NULL,
    CONSTRAINT chk_trips_status CHECK (status IN ('SCHEDULED', 'IN_PROGRESS', 'COMPLETED', 'CANCELLED'))
);

CREATE INDEX idx_trips_route ON trips(route_id);
CREATE INDEX idx_trips_vehicle ON trips(vehicle_id);
CREATE INDEX idx_trips_driver ON trips(driver_id);
CREATE INDEX idx_trips_date ON trips(trip_date);
CREATE INDEX idx_trips_status ON trips(status);

COMMENT ON TABLE trips IS 'Actual trip instances with timing and assignment data';
COMMENT ON COLUMN trips.delay_minutes IS 'Delay from scheduled time (negative if early)';

-- ============================================================================
-- 9. RIDERSHIP TABLE
-- Description: Passenger boarding/alighting data per stop per trip
-- ============================================================================
PROMPT Creating RIDERSHIP table...

CREATE TABLE ridership (
    ridership_id        NUMBER(15) PRIMARY KEY,
    trip_id             NUMBER(15) NOT NULL,
    stop_id             NUMBER(10) NOT NULL,
    boarding_count      NUMBER(5) DEFAULT 0 NOT NULL,
    alighting_count     NUMBER(5) DEFAULT 0 NOT NULL,
    timestamp           TIMESTAMP NOT NULL,
    occupancy_after     NUMBER(5),
    recorded_by         VARCHAR2(50),
    CONSTRAINT fk_ridership_trip FOREIGN KEY (trip_id) REFERENCES trips(trip_id) ON DELETE CASCADE,
    CONSTRAINT fk_ridership_stop FOREIGN KEY (stop_id) REFERENCES stops(stop_id),
    CONSTRAINT chk_ridership_boarding CHECK (boarding_count >= 0),
    CONSTRAINT chk_ridership_alighting CHECK (alighting_count >= 0),
    CONSTRAINT chk_ridership_occupancy CHECK (occupancy_after >= 0)
);

CREATE INDEX idx_ridership_trip ON ridership(trip_id);
CREATE INDEX idx_ridership_stop ON ridership(stop_id);
CREATE INDEX idx_ridership_time ON ridership(timestamp);

COMMENT ON TABLE ridership IS 'Detailed passenger boarding/alighting at stop level';
COMMENT ON COLUMN ridership.occupancy_after IS 'Total passengers on vehicle after this stop';

-- ============================================================================
-- 10. FARE_STRUCTURE TABLE
-- Description: Pricing rules for routes and passenger types
-- ============================================================================
PROMPT Creating FARE_STRUCTURE table...

CREATE TABLE fare_structure (
    fare_id             NUMBER(10) PRIMARY KEY,
    route_id            NUMBER(10) NOT NULL,
    passenger_type      VARCHAR2(30) NOT NULL,
    fare_amount         NUMBER(6,2) NOT NULL,
    distance_based      CHAR(1) DEFAULT 'N' NOT NULL,
    effective_date      DATE NOT NULL,
    end_date            DATE,
    CONSTRAINT fk_fare_route FOREIGN KEY (route_id) REFERENCES routes(route_id) ON DELETE CASCADE,
    CONSTRAINT chk_fare_passenger CHECK (passenger_type IN ('ADULT', 'STUDENT', 'SENIOR', 'CHILD')),
    CONSTRAINT chk_fare_amount CHECK (fare_amount >= 0),
    CONSTRAINT chk_fare_distance CHECK (distance_based IN ('Y', 'N'))
);

CREATE INDEX idx_fare_route ON fare_structure(route_id);
CREATE INDEX idx_fare_effective ON fare_structure(effective_date);

COMMENT ON TABLE fare_structure IS 'Fare pricing rules by route and passenger type';

-- ============================================================================
-- 11. TRANSACTIONS TABLE
-- Description: Financial transactions for ticket purchases
-- ============================================================================
PROMPT Creating TRANSACTIONS table...

CREATE TABLE transactions (
    transaction_id      NUMBER(15) PRIMARY KEY,
    trip_id             NUMBER(15),
    fare_id             NUMBER(10) NOT NULL,
    transaction_time    TIMESTAMP NOT NULL,
    payment_method      VARCHAR2(20) NOT NULL,
    amount              NUMBER(8,2) NOT NULL,
    passenger_count     NUMBER(2) DEFAULT 1 NOT NULL,
    CONSTRAINT fk_trans_trip FOREIGN KEY (trip_id) REFERENCES trips(trip_id) ON DELETE SET NULL,
    CONSTRAINT fk_trans_fare FOREIGN KEY (fare_id) REFERENCES fare_structure(fare_id),
    CONSTRAINT chk_trans_payment CHECK (payment_method IN ('CASH', 'CARD', 'MOBILE', 'PASS')),
    CONSTRAINT chk_trans_amount CHECK (amount >= 0),
    CONSTRAINT chk_trans_count CHECK (passenger_count > 0)
);

CREATE INDEX idx_trans_trip ON transactions(trip_id);
CREATE INDEX idx_trans_fare ON transactions(fare_id);
CREATE INDEX idx_trans_time ON transactions(transaction_time);
CREATE INDEX idx_trans_method ON transactions(payment_method);

COMMENT ON TABLE transactions IS 'Financial transactions for ticket purchases';

-- ============================================================================
-- 12. AUDIT_LOG TABLE
-- Description: Comprehensive audit trail for all changes
-- ============================================================================
PROMPT Creating AUDIT_LOG table...

CREATE TABLE audit_log (
    audit_id            NUMBER(15) PRIMARY KEY,
    table_name          VARCHAR2(50) NOT NULL,
    operation_type      VARCHAR2(10) NOT NULL,
    record_id           NUMBER(15),
    old_values          CLOB,
    new_values          CLOB,
    modified_by         VARCHAR2(50) NOT NULL,
    modification_date   TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
    session_info        VARCHAR2(200),
    CONSTRAINT chk_audit_op CHECK (operation_type IN ('INSERT', 'UPDATE', 'DELETE'))
);

CREATE INDEX idx_audit_table ON audit_log(table_name);
CREATE INDEX idx_audit_date ON audit_log(modification_date);
CREATE INDEX idx_audit_user ON audit_log(modified_by);

COMMENT ON TABLE audit_log IS 'Audit trail tracking all database changes';

-- ============================================================================
-- CREATE SEQUENCES FOR PRIMARY KEYS
-- ============================================================================
PROMPT Creating sequences for primary key generation...

CREATE SEQUENCE seq_routes START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_stops START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_vehicle_types START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_vehicles START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_drivers START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_schedules START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_trips START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_ridership START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_fare_structure START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_transactions START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_audit_log START WITH 1 INCREMENT BY 1 NOCACHE;

-- ============================================================================
-- VERIFICATION
-- ============================================================================
PROMPT 
PROMPT ========================================
PROMPT Verifying table creation...
PROMPT ========================================

SELECT table_name, num_rows 
FROM user_tables 
WHERE table_name IN (
    'ROUTES', 'STOPS', 'ROUTE_STOPS', 'VEHICLE_TYPES', 'VEHICLES', 
    'DRIVERS', 'SCHEDULES', 'TRIPS', 'RIDERSHIP', 
    'FARE_STRUCTURE', 'TRANSACTIONS', 'AUDIT_LOG'
)
ORDER BY table_name;

PROMPT 
PROMPT ========================================
PROMPT Verifying sequence creation...
PROMPT ========================================

SELECT sequence_name, last_number 
FROM user_sequences 
WHERE sequence_name LIKE 'SEQ_%'
ORDER BY sequence_name;

PROMPT 
PROMPT ========================================
PROMPT Table Creation Complete!
PROMPT Total Tables Created: 12
PROMPT Total Sequences Created: 11
PROMPT ========================================

-- End of script