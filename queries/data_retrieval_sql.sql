-- ============================================================================
-- Public Transport Demand Prediction System
-- Script: data_retrieval.sql
-- Description: Basic data retrieval queries
-- Author: [Your Name]
-- Date: [Date]
-- ============================================================================

SET LINESIZE 200
SET PAGESIZE 100

PROMPT ========================================
PROMPT Basic Data Retrieval Queries
PROMPT ========================================

-- ============================================================================
-- 1. View all active routes
-- ============================================================================
PROMPT 
PROMPT Query 1: All Active Routes
PROMPT ========================================

SELECT 
    route_id,
    route_name,
    route_type,
    origin,
    destination,
    distance_km,
    status
FROM routes
WHERE status = 'ACTIVE'
ORDER BY route_name;

-- ============================================================================
-- 2. View all stops with accessibility info
-- ============================================================================
PROMPT 
PROMPT Query 2: All Stops
PROMPT ========================================

SELECT 
    stop_id,
    stop_name,
    stop_type,
    CASE accessibility 
        WHEN 'Y' THEN 'Accessible' 
        ELSE 'Not Accessible' 
    END AS accessibility_status
FROM stops
ORDER BY stop_name;

-- ============================================================================
-- 3. View route with all its stops in sequence
-- ============================================================================
PROMPT 
PROMPT Query 3: Route 101 with All Stops
PROMPT ========================================

SELECT 
    r.route_name,
    rs.stop_sequence,
    s.stop_name,
    rs.distance_from_start,
    rs.avg_travel_time
FROM routes r
JOIN route_stops rs ON r.route_id = rs.route_id
JOIN stops s ON rs.stop_id = s.stop_id
WHERE r.route_id = 1
ORDER BY rs.stop_sequence;

-- ============================================================================
-- 4. View all vehicles with their types
-- ============================================================================
PROMPT 
PROMPT Query 4: All Vehicles
PROMPT ========================================

SELECT 
    v.vehicle_number,
    vt.type_name,
    v.capacity,
    v.manufacture_year,
    v.status,
    v.last_maintenance
FROM vehicles v
JOIN vehicle_types vt ON v.type_id = vt.type_id
ORDER BY v.vehicle_number;

-- ============================================================================
-- 5. View all drivers
-- ============================================================================
PROMPT 
PROMPT Query 5: All Active Drivers
PROMPT ========================================

SELECT 
    driver_id,
    first_name || ' ' || last_name AS driver_name,
    license_number,
    hire_date,
    status,
    phone
FROM drivers
WHERE status = 'ACTIVE'
ORDER BY last_name, first_name;

-- ============================================================================
-- 6. View today's scheduled trips
-- ============================================================================
PROMPT 
PROMPT Query 6: Today's Trips
PROMPT ========================================

SELECT 
    t.trip_id,
    r.route_name,
    v.vehicle_number,
    d.first_name || ' ' || d.last_name AS driver_name,
    t.actual_departure,
    t.status
FROM trips t
JOIN routes r ON t.route_id = r.route_id
JOIN vehicles v ON t.vehicle_id = v.vehicle_id
JOIN drivers d ON t.driver_id = d.driver_id
WHERE t.trip_date = TRUNC(SYSDATE)
ORDER BY t.actual_departure;

-- ============================================================================
-- 7. View ridership for a specific trip
-- ============================================================================
PROMPT 
PROMPT Query 7: Ridership for Trip 1
PROMPT ========================================

SELECT 
    s.stop_name,
    r.boarding_count,
    r.alighting_count,
    r.occupancy_after,
    TO_CHAR(r.timestamp, 'HH24:MI:SS') AS time
FROM ridership r
JOIN stops s ON r.stop_id = s.stop_id
WHERE r.trip_id = 1
ORDER BY r.timestamp;

-- ============================================================================
-- 8. View fare structure for all routes
-- ============================================================================
PROMPT 
PROMPT Query 8: Current Fare Structure
PROMPT ========================================

SELECT 
    r.route_name,
    f.passenger_type,
    f.fare_amount,
    f.effective_date
FROM fare_structure f
JOIN routes r ON f.route_id = r.route_id
WHERE f.end_date IS NULL
ORDER BY r.route_name, f.passenger_type;

-- ============================================================================
-- 9. View recent transactions
-- ============================================================================
PROMPT 
PROMPT Query 9: Recent Transactions (Last 24 Hours)
PROMPT ========================================

SELECT 
    t.transaction_id,
    r.route_name,
    tr.payment_method,
    tr.amount,
    tr.passenger_count,
    TO_CHAR(tr.transaction_time, 'YYYY-MM-DD HH24:MI') AS transaction_time
FROM transactions tr
JOIN trips t ON tr.trip_id = t.trip_id
JOIN routes r ON t.route_id = r.route_id
WHERE tr.transaction_time >= SYSTIMESTAMP - 1
ORDER BY tr.transaction_time DESC;

-- ============================================================================
-- 10. Count records in all tables
-- ============================================================================
PROMPT 
PROMPT Query 10: Record Counts
PROMPT ========================================

SELECT 'ROUTES' AS table_name, COUNT(*) AS record_count FROM routes
UNION ALL
SELECT 'STOPS', COUNT(*) FROM stops
UNION ALL
SELECT 'VEHICLES', COUNT(*) FROM vehicles
UNION ALL
SELECT 'DRIVERS', COUNT(*) FROM drivers
UNION ALL
SELECT 'TRIPS', COUNT(*) FROM trips
UNION ALL
SELECT 'RIDERSHIP', COUNT(*) FROM ridership
UNION ALL
SELECT 'TRANSACTIONS', COUNT(*) FROM transactions
ORDER BY table_name;

PROMPT 
PROMPT ========================================
PROMPT Data Retrieval Queries Complete!
PROMPT ========================================

-- End of script