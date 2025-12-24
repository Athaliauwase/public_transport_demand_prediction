-- ============================================================================
-- Public Transport Demand Prediction System
-- Script: analytics_queries.sql
-- Description: Advanced analytical queries for insights and BI
-- Author: [Your Name]
-- Date: [Date]
-- ============================================================================

SET LINESIZE 200
SET PAGESIZE 100

PROMPT ========================================
PROMPT Analytics Queries for Business Intelligence
PROMPT ========================================

-- ============================================================================
-- 1. Peak Hours Analysis by Route
-- ============================================================================
PROMPT 
PROMPT Query 1: Peak Hours by Route (Last 30 Days)
PROMPT ========================================

SELECT 
    r.route_name,
    EXTRACT(HOUR FROM rd.timestamp) AS hour_of_day,
    ROUND(AVG(rd.boarding_count), 2) AS avg_boarding,
    COUNT(DISTINCT t.trip_id) AS trip_count
FROM ridership rd
JOIN trips t ON rd.trip_id = t.trip_id
JOIN routes r ON t.route_id = r.route_id
WHERE t.trip_date >= SYSDATE - 30
GROUP BY r.route_name, EXTRACT(HOUR FROM rd.timestamp)
ORDER BY r.route_name, avg_boarding DESC;

-- ============================================================================
-- 2. Route Performance Summary
-- ============================================================================
PROMPT 
PROMPT Query 2: Route Performance (Last 7 Days)
PROMPT ========================================

SELECT 
    r.route_name,
    COUNT(DISTINCT t.trip_id) AS total_trips,
    SUM(rd.boarding_count) AS total_ridership,
    ROUND(AVG(rd.occupancy_after), 2) AS avg_occupancy,
    SUM(tr.amount) AS total_revenue,
    ROUND(SUM(tr.amount) / COUNT(DISTINCT t.trip_id), 2) AS revenue_per_trip
FROM routes r
LEFT JOIN trips t ON r.route_id = t.route_id AND t.trip_date >= SYSDATE - 7
LEFT JOIN ridership rd ON t.trip_id = rd.trip_id
LEFT JOIN transactions tr ON t.trip_id = tr.trip_id
WHERE r.status = 'ACTIVE'
GROUP BY r.route_name
ORDER BY total_ridership DESC;

-- ============================================================================
-- 3. Busiest Stops Analysis
-- ============================================================================
PROMPT 
PROMPT Query 3: Top 10 Busiest Stops
PROMPT ========================================

SELECT 
    s.stop_name,
    COUNT(DISTINCT rd.trip_id) AS trip_count,
    SUM(rd.boarding_count) AS total_boarding,
    SUM(rd.alighting_count) AS total_alighting,
    SUM(rd.boarding_count + rd.alighting_count) AS total_activity
FROM stops s
JOIN ridership rd ON s.stop_id = rd.stop_id
JOIN trips t ON rd.trip_id = t.trip_id
WHERE t.trip_date >= SYSDATE - 30
GROUP BY s.stop_name
ORDER BY total_activity DESC
FETCH FIRST 10 ROWS ONLY;

-- ============================================================================
-- 4. On-Time Performance by Route
-- ============================================================================
PROMPT 
PROMPT Query 4: On-Time Performance
PROMPT ========================================

SELECT 
    r.route_name,
    COUNT(*) AS total_trips,
    COUNT(CASE WHEN ABS(t.delay_minutes) <= 5 THEN 1 END) AS ontime_trips,
    ROUND(COUNT(CASE WHEN ABS(t.delay_minutes) <= 5 THEN 1 END) * 100.0 / COUNT(*), 2) AS ontime_percentage,
    ROUND(AVG(t.delay_minutes), 2) AS avg_delay_minutes
FROM trips t
JOIN routes r ON t.route_id = r.route_id
WHERE t.status = 'COMPLETED'
  AND t.trip_date >= SYSDATE - 30
GROUP BY r.route_name
ORDER BY ontime_percentage DESC;

-- ============================================================================
-- 5. Vehicle Utilization Analysis
-- ============================================================================
PROMPT 
PROMPT Query 5: Vehicle Utilization (Last 7 Days)
PROMPT ========================================

SELECT 
    v.vehicle_number,
    vt.type_name,
    COUNT(DISTINCT t.trip_id) AS trips_completed,
    ROUND(AVG(rd.occupancy_after), 2) AS avg_occupancy,
    ROUND((AVG(rd.occupancy_after) / v.capacity) * 100, 2) AS utilization_pct
FROM vehicles v
JOIN vehicle_types vt ON v.type_id = vt.type_id
LEFT JOIN trips t ON v.vehicle_id = t.vehicle_id AND t.trip_date >= SYSDATE - 7
LEFT JOIN ridership rd ON t.trip_id = rd.trip_id
WHERE v.status = 'ACTIVE'
GROUP BY v.vehicle_number, vt.type_name, v.capacity
ORDER BY utilization_pct DESC;

-- ============================================================================
-- 6. Revenue Analysis by Payment Method
-- ============================================================================
PROMPT 
PROMPT Query 6: Revenue by Payment Method
PROMPT ========================================

SELECT 
    payment_method,
    COUNT(*) AS transaction_count,
    SUM(amount) AS total_revenue,
    ROUND(AVG(amount), 2) AS avg_transaction,
    ROUND(SUM(amount) * 100.0 / SUM(SUM(amount)) OVER(), 2) AS revenue_percentage
FROM transactions
WHERE transaction_time >= SYSTIMESTAMP - 30
GROUP BY payment_method
ORDER BY total_revenue DESC;

-- ============================================================================
-- 7. Daily Ridership Trends
-- ============================================================================
PROMPT 
PROMPT Query 7: Daily Ridership Trend (Last 14 Days)
PROMPT ========================================

SELECT 
    t.trip_date,
    TO_CHAR(t.trip_date, 'Day') AS day_of_week,
    COUNT(DISTINCT t.trip_id) AS trips,
    SUM(rd.boarding_count) AS total_ridership,
    ROUND(AVG(rd.occupancy_after), 2) AS avg_occupancy
FROM trips t
LEFT JOIN ridership rd ON t.trip_id = rd.trip_id
WHERE t.trip_date >= SYSDATE - 14
GROUP BY t.trip_date
ORDER BY t.trip_date DESC;

-- ============================================================================
-- 8. Route Efficiency Ranking
-- ============================================================================
PROMPT 
PROMPT Query 8: Route Efficiency Ranking
PROMPT ========================================

SELECT 
    r.route_name,
    r.distance_km,
    COUNT(DISTINCT t.trip_id) AS total_trips,
    SUM(rd.boarding_count) AS total_ridership,
    ROUND(SUM(rd.boarding_count) / COUNT(DISTINCT t.trip_id), 2) AS avg_ridership_per_trip,
    ROUND(SUM(tr.amount) / r.distance_km, 2) AS revenue_per_km
FROM routes r
LEFT JOIN trips t ON r.route_id = t.route_id AND t.trip_date >= SYSDATE - 7
LEFT JOIN ridership rd ON t.trip_id = rd.trip_id
LEFT JOIN transactions tr ON t.trip_id = tr.trip_id
WHERE r.status = 'ACTIVE'
GROUP BY r.route_name, r.distance_km
ORDER BY revenue_per_km DESC;

-- ============================================================================
-- 9. Driver Performance
-- ============================================================================
PROMPT 
PROMPT Query 9: Driver Performance (Last 30 Days)
PROMPT ========================================

SELECT 
    d.first_name || ' ' || d.last_name AS driver_name,
    COUNT(DISTINCT t.trip_id) AS trips_completed,
    SUM(rd.boarding_count) AS total_passengers,
    COUNT(CASE WHEN ABS(t.delay_minutes) <= 5 THEN 1 END) AS ontime_trips,
    ROUND(COUNT(CASE WHEN ABS(t.delay_minutes) <= 5 THEN 1 END) * 100.0 / COUNT(*), 2) AS ontime_pct
FROM drivers d
LEFT JOIN trips t ON d.driver_id = t.driver_id 
    AND t.trip_date >= SYSDATE - 30 
    AND t.status = 'COMPLETED'
LEFT JOIN ridership rd ON t.trip_id = rd.trip_id
WHERE d.status = 'ACTIVE'
GROUP BY d.first_name, d.last_name
ORDER BY trips_completed DESC;

-- ============================================================================
-- 10. Passenger Type Revenue Distribution
-- ============================================================================
PROMPT 
PROMPT Query 10: Revenue by Passenger Type
PROMPT ========================================

SELECT 
    f.passenger_type,
    COUNT(tr.transaction_id) AS transaction_count,
    SUM(tr.amount) AS total_revenue,
    ROUND(AVG(tr.amount), 2) AS avg_fare
FROM transactions tr
JOIN fare_structure f ON tr.fare_id = f.fare_id
WHERE tr.transaction_time >= SYSTIMESTAMP - 30
GROUP BY f.passenger_type
ORDER BY total_revenue DESC;

-- ============================================================================
-- 11. Hourly Demand Pattern (All Routes)
-- ============================================================================
PROMPT 
PROMPT Query 11: System-Wide Hourly Demand Pattern
PROMPT ========================================

SELECT 
    EXTRACT(HOUR FROM rd.timestamp) AS hour_of_day,
    COUNT(DISTINCT t.trip_id) AS trips,
    SUM(rd.boarding_count) AS total_boarding,
    ROUND(AVG(rd.occupancy_after), 2) AS avg_occupancy
FROM ridership rd
JOIN trips t ON rd.trip_id = t.trip_id
WHERE t.trip_date >= SYSDATE - 7
GROUP BY EXTRACT(HOUR FROM rd.timestamp)
ORDER BY hour_of_day;

-- ============================================================================
-- 12. Route Comparison Matrix
-- ============================================================================
PROMPT 
PROMPT Query 12: Route Comparison (Key Metrics)
PROMPT ========================================

SELECT 
    r.route_name,
    r.route_type,
    r.distance_km,
    COUNT(DISTINCT t.trip_id) AS trips,
    SUM(rd.boarding_count) AS ridership,
    SUM(tr.amount) AS revenue,
    ROUND(SUM(tr.amount) / NULLIF(SUM(rd.boarding_count), 0), 2) AS revenue_per_passenger
FROM routes r
LEFT JOIN trips t ON r.route_id = t.route_id AND t.trip_date >= SYSDATE - 7
LEFT JOIN ridership rd ON t.trip_id = rd.trip_id
LEFT JOIN transactions tr ON t.trip_id = tr.trip_id
WHERE r.status = 'ACTIVE'
GROUP BY r.route_name, r.route_type, r.distance_km
ORDER BY ridership DESC;

PROMPT 
PROMPT ========================================
PROMPT Analytics Queries Complete!
PROMPT ========================================

-- End of script