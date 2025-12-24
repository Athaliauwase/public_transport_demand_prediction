-- ============================================================================
-- Public Transport Demand Prediction System
-- Script: 02_insert_data.sql
-- Description: Inserts sample data for testing and demonstration
-- Author: [Your Name]
-- Date: [Date]
-- ============================================================================

SET ECHO ON
SET FEEDBACK ON
SET SERVEROUTPUT ON

PROMPT ========================================
PROMPT Inserting Sample Data
PROMPT ========================================

-- ============================================================================
-- 1. INSERT ROUTES
-- ============================================================================
PROMPT Inserting routes...

INSERT INTO routes VALUES (seq_routes.NEXTVAL, 'Route 101', 'Bus', 'Central Station', 'Airport Terminal', 25.50, 'ACTIVE', SYSDATE);
INSERT INTO routes VALUES (seq_routes.NEXTVAL, 'Route 202', 'Bus', 'North Plaza', 'South Mall', 18.30, 'ACTIVE', SYSDATE);
INSERT INTO routes VALUES (seq_routes.NEXTVAL, 'Red Line', 'Metro', 'North Terminal', 'South Terminal', 32.00, 'ACTIVE', SYSDATE);
INSERT INTO routes VALUES (seq_routes.NEXTVAL, 'Blue Line', 'Metro', 'East Station', 'West Station', 28.50, 'ACTIVE', SYSDATE);
INSERT INTO routes VALUES (seq_routes.NEXTVAL, 'Route 305', 'Bus', 'University Campus', 'Downtown', 12.80, 'ACTIVE', SYSDATE);
INSERT INTO routes VALUES (seq_routes.NEXTVAL, 'Express 1', 'Bus', 'Airport', 'Business District', 22.00, 'ACTIVE', SYSDATE);
INSERT INTO routes VALUES (seq_routes.NEXTVAL, 'Route 450', 'Tram', 'Old Town', 'New City', 15.60, 'MAINTENANCE', SYSDATE);
INSERT INTO routes VALUES (seq_routes.NEXTVAL, 'Green Line', 'Metro', 'Park Station', 'Harbor Station', 20.40, 'ACTIVE', SYSDATE);

COMMIT;

-- ============================================================================
-- 2. INSERT STOPS
-- ============================================================================
PROMPT Inserting stops...

INSERT INTO stops VALUES (seq_stops.NEXTVAL, 'Central Station', -1.9536, 30.0606, 'TERMINAL', 'Y', SYSDATE);
INSERT INTO stops VALUES (seq_stops.NEXTVAL, 'Market Square', -1.9556, 30.0626, 'REGULAR', 'Y', SYSDATE);
INSERT INTO stops VALUES (seq_stops.NEXTVAL, 'City Hospital', -1.9576, 30.0646, 'REGULAR', 'Y', SYSDATE);
INSERT INTO stops VALUES (seq_stops.NEXTVAL, 'University Gate', -1.9596, 30.0666, 'REGULAR', 'Y', SYSDATE);
INSERT INTO stops VALUES (seq_stops.NEXTVAL, 'Shopping Mall', -1.9616, 30.0686, 'REGULAR', 'Y', SYSDATE);
INSERT INTO stops VALUES (seq_stops.NEXTVAL, 'Airport Terminal', -1.9636, 30.0706, 'TERMINAL', 'Y', SYSDATE);
INSERT INTO stops VALUES (seq_stops.NEXTVAL, 'North Plaza', -1.9456, 30.0586, 'TERMINAL', 'Y', SYSDATE);
INSERT INTO stops VALUES (seq_stops.NEXTVAL, 'Tech Park', -1.9476, 30.0606, 'REGULAR', 'N', SYSDATE);
INSERT INTO stops VALUES (seq_stops.NEXTVAL, 'Sports Complex', -1.9496, 30.0626, 'REGULAR', 'Y', SYSDATE);
INSERT INTO stops VALUES (seq_stops.NEXTVAL, 'South Mall', -1.9656, 30.0726, 'TERMINAL', 'Y', SYSDATE);
INSERT INTO stops VALUES (seq_stops.NEXTVAL, 'Business District', -1.9516, 30.0646, 'REGULAR', 'Y', SYSDATE);
INSERT INTO stops VALUES (seq_stops.NEXTVAL, 'Park Station', -1.9676, 30.0746, 'TERMINAL', 'Y', SYSDATE);

COMMIT;

-- ============================================================================
-- 3. INSERT ROUTE_STOPS
-- ============================================================================
PROMPT Inserting route-stop mappings...

-- Route 101: Central Station to Airport Terminal
INSERT INTO route_stops VALUES (1, 1, 1, 0.00, 0);
INSERT INTO route_stops VALUES (1, 2, 2, 3.50, 8);
INSERT INTO route_stops VALUES (1, 3, 3, 8.20, 10);
INSERT INTO route_stops VALUES (1, 4, 4, 14.50, 12);
INSERT INTO route_stops VALUES (1, 5, 5, 20.00, 11);
INSERT INTO route_stops VALUES (1, 6, 6, 25.50, 9);

-- Route 202: North Plaza to South Mall
INSERT INTO route_stops VALUES (2, 7, 1, 0.00, 0);
INSERT INTO route_stops VALUES (2, 8, 2, 5.20, 10);
INSERT INTO route_stops VALUES (2, 9, 3, 11.40, 12);
INSERT INTO route_stops VALUES (2, 10, 4, 18.30, 13);

-- Red Line Metro
INSERT INTO route_stops VALUES (3, 7, 1, 0.00, 0);
INSERT INTO route_stops VALUES (3, 1, 2, 8.00, 6);
INSERT INTO route_stops VALUES (3, 5, 3, 16.00, 7);
INSERT INTO route_stops VALUES (3, 10, 4, 24.00, 8);
INSERT INTO route_stops VALUES (3, 12, 5, 32.00, 9);

-- Route 305: University to Downtown
INSERT INTO route_stops VALUES (5, 4, 1, 0.00, 0);
INSERT INTO route_stops VALUES (5, 3, 2, 4.20, 8);
INSERT INTO route_stops VALUES (5, 2, 3, 8.60, 9);
INSERT INTO route_stops VALUES (5, 1, 4, 12.80, 8);

COMMIT;

-- ============================================================================
-- 4. INSERT VEHICLE_TYPES
-- ============================================================================
PROMPT Inserting vehicle types...

INSERT INTO vehicle_types VALUES (seq_vehicle_types.NEXTVAL, 'Standard Bus', 45, 'Diesel', 'Regular city bus');
INSERT INTO vehicle_types VALUES (seq_vehicle_types.NEXTVAL, 'Articulated Bus', 80, 'Hybrid', 'Extended capacity bus');
INSERT INTO vehicle_types VALUES (seq_vehicle_types.NEXTVAL, 'Metro Train - 4 Car', 200, 'Electric', '4-car metro configuration');
INSERT INTO vehicle_types VALUES (seq_vehicle_types.NEXTVAL, 'Metro Train - 6 Car', 300, 'Electric', '6-car metro configuration');
INSERT INTO vehicle_types VALUES (seq_vehicle_types.NEXTVAL, 'Electric Bus', 40, 'Electric', 'Zero emission bus');
INSERT INTO vehicle_types VALUES (seq_vehicle_types.NEXTVAL, 'Tram', 60, 'Electric', 'Light rail tram');

COMMIT;

-- ============================================================================
-- 5. INSERT VEHICLES
-- ============================================================================
PROMPT Inserting vehicles...

INSERT INTO vehicles VALUES (seq_vehicles.NEXTVAL, 'BUS-1001', 1, 45, 2020, 'ACTIVE', DATE '2024-12-01');
INSERT INTO vehicles VALUES (seq_vehicles.NEXTVAL, 'BUS-1002', 1, 45, 2020, 'ACTIVE', DATE '2024-11-15');
INSERT INTO vehicles VALUES (seq_vehicles.NEXTVAL, 'BUS-1003', 1, 45, 2019, 'ACTIVE', DATE '2024-12-10');
INSERT INTO vehicles VALUES (seq_vehicles.NEXTVAL, 'BUS-2001', 2, 80, 2022, 'ACTIVE', DATE '2024-12-05');
INSERT INTO vehicles VALUES (seq_vehicles.NEXTVAL, 'BUS-2002', 2, 80, 2022, 'ACTIVE', DATE '2024-11-20');
INSERT INTO vehicles VALUES (seq_vehicles.NEXTVAL, 'METRO-R01', 3, 200, 2021, 'ACTIVE', DATE '2024-12-12');
INSERT INTO vehicles VALUES (seq_vehicles.NEXTVAL, 'METRO-R02', 3, 200, 2021, 'ACTIVE', DATE '2024-11-28');
INSERT INTO vehicles VALUES (seq_vehicles.NEXTVAL, 'METRO-B01', 4, 300, 2023, 'ACTIVE', DATE '2024-12-08');
INSERT INTO vehicles VALUES (seq_vehicles.NEXTVAL, 'EBUS-3001', 5, 40, 2023, 'ACTIVE', DATE '2024-12-15');
INSERT INTO vehicles VALUES (seq_vehicles.NEXTVAL, 'BUS-1004', 1, 45, 2018, 'MAINTENANCE', DATE '2024-10-20');

COMMIT;

-- ============================================================================
-- 6. INSERT DRIVERS
-- ============================================================================
PROMPT Inserting drivers...

INSERT INTO drivers VALUES (seq_drivers.NEXTVAL, 'John', 'Doe', 'CDL-123456', DATE '2020-01-15', 'ACTIVE', '+250788123456');
INSERT INTO drivers VALUES (seq_drivers.NEXTVAL, 'Jane', 'Smith', 'CDL-234567', DATE '2021-03-20', 'ACTIVE', '+250788234567');
INSERT INTO drivers VALUES (seq_drivers.NEXTVAL, 'Michael', 'Johnson', 'CDL-345678', DATE '2019-07-10', 'ACTIVE', '+250788345678');
INSERT INTO drivers VALUES (seq_drivers.NEXTVAL, 'Sarah', 'Williams', 'CDL-456789', DATE '2022-02-05', 'ACTIVE', '+250788456789');
INSERT INTO drivers VALUES (seq_drivers.NEXTVAL, 'David', 'Brown', 'CDL-567890', DATE '2020-11-12', 'ACTIVE', '+250788567890');
INSERT INTO drivers VALUES (seq_drivers.NEXTVAL, 'Emily', 'Davis', 'CDL-678901', DATE '2023-01-08', 'ACTIVE', '+250788678901');
INSERT INTO drivers VALUES (seq_drivers.NEXTVAL, 'Robert', 'Miller', 'CDL-789012', DATE '2018-05-25', 'ON_LEAVE', '+250788789012');
INSERT INTO drivers VALUES (seq_drivers.NEXTVAL, 'Lisa', 'Wilson', 'CDL-890123', DATE '2021-09-14', 'ACTIVE', '+250788890123');

COMMIT;

-- ============================================================================
-- 7. INSERT SCHEDULES
-- ============================================================================
PROMPT Inserting schedules...

-- Route 101 schedules (Weekday morning rush)
INSERT INTO schedules VALUES (seq_schedules.NEXTVAL, 1, TIMESTAMP '2024-12-24 06:00:00', TIMESTAMP '2024-12-24 07:05:00', 'WEEKDAY', 15, DATE '2024-01-01', NULL);
INSERT INTO schedules VALUES (seq_schedules.NEXTVAL, 1, TIMESTAMP '2024-12-24 06:15:00', TIMESTAMP '2024-12-24 07:20:00', 'WEEKDAY', 15, DATE '2024-01-01', NULL);
INSERT INTO schedules VALUES (seq_schedules.NEXTVAL, 1, TIMESTAMP '2024-12-24 06:30:00', TIMESTAMP '2024-12-24 07:35:00', 'WEEKDAY', 15, DATE '2024-01-01', NULL);
INSERT INTO schedules VALUES (seq_schedules.NEXTVAL, 1, TIMESTAMP '2024-12-24 07:00:00', TIMESTAMP '2024-12-24 08:05:00', 'WEEKDAY', 15, DATE '2024-01-01', NULL);

-- Route 202 schedules
INSERT INTO schedules VALUES (seq_schedules.NEXTVAL, 2, TIMESTAMP '2024-12-24 06:30:00', TIMESTAMP '2024-12-24 07:20:00', 'WEEKDAY', 20, DATE '2024-01-01', NULL);
INSERT INTO schedules VALUES (seq_schedules.NEXTVAL, 2, TIMESTAMP '2024-12-24 07:00:00', TIMESTAMP '2024-12-24 07:50:00', 'WEEKDAY', 20, DATE '2024-01-01', NULL);

-- Red Line Metro schedules
INSERT INTO schedules VALUES (seq_schedules.NEXTVAL, 3, TIMESTAMP '2024-12-24 06:00:00', TIMESTAMP '2024-12-24 06:40:00', 'WEEKDAY', 10, DATE '2024-01-01', NULL);
INSERT INTO schedules VALUES (seq_schedules.NEXTVAL, 3, TIMESTAMP '2024-12-24 06:10:00', TIMESTAMP '2024-12-24 06:50:00', 'WEEKDAY', 10, DATE '2024-01-01', NULL);
INSERT INTO schedules VALUES (seq_schedules.NEXTVAL, 3, TIMESTAMP '2024-12-24 06:20:00', TIMESTAMP '2024-12-24 07:00:00', 'WEEKDAY', 10, DATE '2024-01-01', NULL);

-- Weekend schedules (lower frequency)
INSERT INTO schedules VALUES (seq_schedules.NEXTVAL, 1, TIMESTAMP '2024-12-28 08:00:00', TIMESTAMP '2024-12-28 09:05:00', 'WEEKEND', 30, DATE '2024-01-01', NULL);

COMMIT;

-- ============================================================================
-- 8. INSERT TRIPS
-- ============================================================================
PROMPT Inserting trips...

-- Morning rush hour trips for Route 101
INSERT INTO trips VALUES (seq_trips.NEXTVAL, 1, 1, 1, 1, TIMESTAMP '2024-12-24 06:02:00', TIMESTAMP '2024-12-24 07:08:00', DATE '2024-12-24', 'COMPLETED', 2);
INSERT INTO trips VALUES (seq_trips.NEXTVAL, 1, 2, 2, 2, TIMESTAMP '2024-12-24 06:15:00', TIMESTAMP '2024-12-24 07:20:00', DATE '2024-12-24', 'COMPLETED', 0);
INSERT INTO trips VALUES (seq_trips.NEXTVAL, 1, 3, 3, 3, TIMESTAMP '2024-12-24 06:33:00', TIMESTAMP '2024-12-24 07:40:00', DATE '2024-12-24', 'COMPLETED', 3);
INSERT INTO trips VALUES (seq_trips.NEXTVAL, 1, 1, 4, 4, TIMESTAMP '2024-12-24 06:58:00', TIMESTAMP '2024-12-24 08:02:00', DATE '2024-12-24', 'COMPLETED', -2);

-- Route 202 trips
INSERT INTO trips VALUES (seq_trips.NEXTVAL, 2, 4, 5, 5, TIMESTAMP '2024-12-24 06:30:00', TIMESTAMP '2024-12-24 07:25:00', DATE '2024-12-24', 'COMPLETED', 0);
INSERT INTO trips VALUES (seq_trips.NEXTVAL, 2, 5, 6, 6, TIMESTAMP '2024-12-24 07:02:00', TIMESTAMP '2024-12-24 07:55:00', DATE '2024-12-24', 'COMPLETED', 2);

-- Red Line Metro trips
INSERT INTO trips VALUES (seq_trips.NEXTVAL, 3, 6, 1, 7, TIMESTAMP '2024-12-24 06:00:00', TIMESTAMP '2024-12-24 06:40:00', DATE '2024-12-24', 'COMPLETED', 0);
INSERT INTO trips VALUES (seq_trips.NEXTVAL, 3, 7, 2, 8, TIMESTAMP '2024-12-24 06:10:00', TIMESTAMP '2024-12-24 06:51:00', DATE '2024-12-24', 'COMPLETED', 1);
INSERT INTO trips VALUES (seq_trips.NEXTVAL, 3, 6, 3, 9, TIMESTAMP '2024-12-24 06:20:00', TIMESTAMP '2024-12-24 07:00:00', DATE '2024-12-24', 'COMPLETED', 0);

-- Previous day trips
INSERT INTO trips VALUES (seq_trips.NEXTVAL, 1, 2, 4, 1, TIMESTAMP '2024-12-23 06:00:00', TIMESTAMP '2024-12-23 07:05:00', DATE '2024-12-23', 'COMPLETED', 0);
INSERT INTO trips VALUES (seq_trips.NEXTVAL, 5, 9, 5, NULL, TIMESTAMP '2024-12-23 08:15:00', TIMESTAMP '2024-12-23 08:50:00', DATE '2024-12-23', 'COMPLETED', 0);

COMMIT;

-- ============================================================================
-- 9. INSERT RIDERSHIP DATA
-- ============================================================================
PROMPT Inserting ridership data...

-- Trip 1 ridership (Route 101, morning rush)
INSERT INTO ridership VALUES (seq_ridership.NEXTVAL, 1, 1, 28, 0, TIMESTAMP '2024-12-24 06:02:00', 28, 'SENSOR');
INSERT INTO ridership VALUES (seq_ridership.NEXTVAL, 1, 2, 15, 5, TIMESTAMP '2024-12-24 06:10:00', 38, 'SENSOR');
INSERT INTO ridership VALUES (seq_ridership.NEXTVAL, 1, 3, 8, 12, TIMESTAMP '2024-12-24 06:22:00', 34, 'SENSOR');
INSERT INTO ridership VALUES (seq_ridership.NEXTVAL, 1, 4, 12, 18, TIMESTAMP '2024-12-24 06:35:00', 28, 'SENSOR');
INSERT INTO ridership VALUES (seq_ridership.NEXTVAL, 1, 5, 5, 10, TIMESTAMP '2024-12-24 06:48:00', 23, 'SENSOR');
INSERT INTO ridership VALUES (seq_ridership.NEXTVAL, 1, 6, 2, 25, TIMESTAMP '2024-12-24 07:08:00', 0, 'SENSOR');

-- Trip 2 ridership
INSERT INTO ridership VALUES (seq_ridership.NEXTVAL, 2, 1, 32, 0, TIMESTAMP '2024-12-24 06:15:00', 32, 'SENSOR');
INSERT INTO ridership VALUES (seq_ridership.NEXTVAL, 2, 2, 18, 8, TIMESTAMP '2024-12-24 06:23:00', 42, 'SENSOR');
INSERT INTO ridership VALUES (seq_ridership.NEXTVAL, 2, 3, 5, 15, TIMESTAMP '2024-12-24 06:35:00', 32, 'SENSOR');
INSERT INTO ridership VALUES (seq_ridership.NEXTVAL, 2, 4, 8, 20, TIMESTAMP '2024-12-24 06:48:00', 20, 'SENSOR');
INSERT INTO ridership VALUES (seq_ridership.NEXTVAL, 2, 5, 3, 8, TIMESTAMP '2024-12-24 07:01:00', 15, 'SENSOR');
INSERT INTO ridership VALUES (seq_ridership.NEXTVAL, 2, 6, 0, 15, TIMESTAMP '2024-12-24 07:20:00', 0, 'SENSOR');

-- Trip 7 ridership (Red Line Metro - high capacity)
INSERT INTO ridership VALUES (seq_ridership.NEXTVAL, 7, 7, 85, 0, TIMESTAMP '2024-12-24 06:00:00', 85, 'SENSOR');
INSERT INTO ridership VALUES (seq_ridership.NEXTVAL, 7, 1, 95, 25, TIMESTAMP '2024-12-24 06:08:00', 155, 'SENSOR');
INSERT INTO ridership VALUES (seq_ridership.NEXTVAL, 7, 5, 45, 80, TIMESTAMP '2024-12-24 06:16:00', 120, 'SENSOR');
INSERT INTO ridership VALUES (seq_ridership.NEXTVAL, 7, 10, 20, 95, TIMESTAMP '2024-12-24 06:25:00', 45, 'SENSOR');
INSERT INTO ridership VALUES (seq_ridership.NEXTVAL, 7, 12, 10, 55, TIMESTAMP '2024-12-24 06:40:00', 0, 'SENSOR');

COMMIT;

-- ============================================================================
-- 10. INSERT FARE_STRUCTURE
-- ============================================================================
PROMPT Inserting fare structure...

-- Route 101 fares
INSERT INTO fare_structure VALUES (seq_fare_structure.NEXTVAL, 1, 'ADULT', 500.00, 'N', DATE '2024-01-01', NULL);
INSERT INTO fare_structure VALUES (seq_fare_structure.NEXTVAL, 1, 'STUDENT', 300.00, 'N', DATE '2024-01-01', NULL);
INSERT INTO fare_structure VALUES (seq_fare_structure.NEXTVAL, 1, 'SENIOR', 250.00, 'N', DATE '2024-01-01', NULL);
INSERT INTO fare_structure VALUES (seq_fare_structure.NEXTVAL, 1, 'CHILD', 200.00, 'N', DATE '2024-01-01', NULL);

-- Route 202 fares
INSERT INTO fare_structure VALUES (seq_fare_structure.NEXTVAL, 2, 'ADULT', 400.00, 'N', DATE '2024-01-01', NULL);
INSERT INTO fare_structure VALUES (seq_fare_structure.NEXTVAL, 2, 'STUDENT', 250.00, 'N', DATE '2024-01-01', NULL);

-- Red Line Metro fares (higher for metro)
INSERT INTO fare_structure VALUES (seq_fare_structure.NEXTVAL, 3, 'ADULT', 600.00, 'N', DATE '2024-01-01', NULL);
INSERT INTO fare_structure VALUES (seq_fare_structure.NEXTVAL, 3, 'STUDENT', 350.00, 'N', DATE '2024-01-01', NULL);
INSERT INTO fare_structure VALUES (seq_fare_structure.NEXTVAL, 3, 'SENIOR', 300.00, 'N', DATE '2024-01-01', NULL);

-- Route 305 fares (short route, lower price)
INSERT INTO fare_structure VALUES (seq_fare_structure.NEXTVAL, 5, 'ADULT', 300.00, 'N', DATE '2024-01-01', NULL);
INSERT INTO fare_structure VALUES (seq_fare_structure.NEXTVAL, 5, 'STUDENT', 200.00, 'N', DATE '2024-01-01', NULL);

COMMIT;

-- ============================================================================
-- 11. INSERT TRANSACTIONS
-- ============================================================================
PROMPT Inserting transactions...

-- Trip 1 transactions
INSERT INTO transactions VALUES (seq_transactions.NEXTVAL, 1, 1, TIMESTAMP '2024-12-24 05:58:00', 'CARD', 500.00, 1);
INSERT INTO transactions VALUES (seq_transactions.NEXTVAL, 1, 2, TIMESTAMP '2024-12-24 06:00:00', 'MOBILE', 300.00, 1);
INSERT INTO transactions VALUES (seq_transactions.NEXTVAL, 1, 1, TIMESTAMP '2024-12-24 06:01:00', 'CASH', 500.00, 1);
INSERT INTO transactions VALUES (seq_transactions.NEXTVAL, 1, 3, TIMESTAMP '2024-12-24 06:01:30', 'CARD', 250.00, 1);

-- Trip 2 transactions
INSERT INTO transactions VALUES (seq_transactions.NEXTVAL, 2, 1, TIMESTAMP '2024-12-24 06:13:00', 'MOBILE', 500.00, 1);
INSERT INTO transactions VALUES (seq_transactions.NEXTVAL, 2, 2, TIMESTAMP '2024-12-24 06:14:00', 'CARD', 600.00, 2);
INSERT INTO transactions VALUES (seq_transactions.NEXTVAL, 2, 1, TIMESTAMP '2024-12-24 06:14:30', 'CASH', 500.00, 1);

-- Trip 7 transactions (Metro - higher volume)
INSERT INTO transactions VALUES (seq_transactions.NEXTVAL, 7, 7, TIMESTAMP '2024-12-24 05:55:00', 'CARD', 600.00, 1);
INSERT INTO transactions VALUES (seq_transactions.NEXTVAL, 7, 8, TIMESTAMP '2024-12-24 05:56:00', 'MOBILE', 350.00, 1);
INSERT INTO transactions VALUES (seq_transactions.NEXTVAL, 7, 7, TIMESTAMP '2024-12-24 05:57:00', 'CARD', 1200.00, 2);
INSERT INTO transactions VALUES (seq_transactions.NEXTVAL, 7, 9, TIMESTAMP '2024-12-24 05:58:00', 'CARD', 300.00, 1);
INSERT INTO transactions VALUES (seq_transactions.NEXTVAL, 7, 7, TIMESTAMP '2024-12-24 05:59:00', 'MOBILE', 600.00, 1);

COMMIT;

-- ============================================================================
-- DATA SUMMARY
-- ============================================================================
PROMPT 
PROMPT ========================================
PROMPT Data Loading Summary
PROMPT ========================================

SELECT 'ROUTES' AS table_name, COUNT(*) AS record_count FROM routes
UNION ALL
SELECT 'STOPS', COUNT(*) FROM stops
UNION ALL
SELECT 'ROUTE_STOPS', COUNT(*) FROM route_stops
UNION ALL
SELECT 'VEHICLE_TYPES', COUNT(*) FROM vehicle_types
UNION ALL
SELECT 'VEHICLES', COUNT(*) FROM vehicles
UNION ALL
SELECT 'DRIVERS', COUNT(*) FROM drivers
UNION ALL
SELECT 'SCHEDULES', COUNT(*) FROM schedules
UNION ALL
SELECT 'TRIPS', COUNT(*) FROM trips
UNION ALL
SELECT 'RIDERSHIP', COUNT(*) FROM ridership
UNION ALL
SELECT 'FARE_STRUCTURE', COUNT(*) FROM fare_structure
UNION ALL
SELECT 'TRANSACTIONS', COUNT(*) FROM transactions
ORDER BY table_name;

PROMPT 
PROMPT ========================================
PROMPT Sample Data Insertion Complete!
PROMPT ========================================

-- End of script