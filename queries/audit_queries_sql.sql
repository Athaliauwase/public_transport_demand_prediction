-- ============================================================================
-- Public Transport Demand Prediction System
-- Script: audit_queries.sql
-- Description: Audit trail and monitoring queries
-- Author: [Your Name]
-- Date: [Date]
-- ============================================================================

SET LINESIZE 200
SET PAGESIZE 100

PROMPT ========================================
PROMPT Audit Trail Queries
PROMPT ========================================

-- ============================================================================
-- 1. Recent Audit Activity (Last 24 Hours)
-- ============================================================================
PROMPT 
PROMPT Query 1: Recent Audit Activity
PROMPT ========================================

SELECT 
    audit_id,
    table_name,
    operation_type,
    record_id,
    modified_by,
    TO_CHAR(modification_date, 'YYYY-MM-DD HH24:MI:SS') AS modification_time
FROM audit_log
WHERE modification_date >= SYSTIMESTAMP - 1
ORDER BY modification_date DESC
FETCH FIRST 20 ROWS ONLY;

-- ============================================================================
-- 2. Audit Activity by Table
-- ============================================================================
PROMPT 
PROMPT Query 2: Audit Activity Summary by Table
PROMPT ========================================

SELECT 
    table_name,
    operation_type,
    COUNT(*) AS operation_count,
    MIN(modification_date) AS first_change,
    MAX(modification_date) AS last_change
FROM audit_log
WHERE modification_date >= SYSTIMESTAMP - 7
GROUP BY table_name, operation_type
ORDER BY table_name, operation_count DESC;

-- ============================================================================
-- 3. Audit Activity by User
-- ============================================================================
PROMPT 
PROMPT Query 3: Audit Activity by User
PROMPT ========================================

SELECT 
    modified_by,
    COUNT(*) AS total_changes,
    COUNT(CASE WHEN operation_type = 'INSERT' THEN 1 END) AS inserts,
    COUNT(CASE WHEN operation_type = 'UPDATE' THEN 1 END) AS updates,
    COUNT(CASE WHEN operation_type = 'DELETE' THEN 1 END) AS deletes,
    MAX(modification_date) AS last_activity
FROM audit_log
WHERE modification_date >= SYSTIMESTAMP - 7
GROUP BY modified_by
ORDER BY total_changes DESC;

-- ============================================================================
-- 4. Route Changes History
-- ============================================================================
PROMPT 
PROMPT Query 4: Route Changes History
PROMPT ========================================

SELECT 
    audit_id,
    operation_type,
    record_id AS route_id,
    old_values,
    new_values,
    modified_by,
    TO_CHAR(modification_date, 'YYYY-MM-DD HH24:MI:SS') AS change_time
FROM audit_log
WHERE table_name = 'ROUTES'
ORDER BY modification_date DESC
FETCH FIRST 10 ROWS ONLY;

-- ============================================================================
-- 5. Trip Modifications
-- ============================================================================
PROMPT 
PROMPT Query 5: Trip Modifications (Last 7 Days)
PROMPT ========================================

SELECT 
    audit_id,
    operation_type,
    record_id AS trip_id,
    modified_by,
    TO_CHAR(modification_date, 'YYYY-MM-DD HH24:MI:SS') AS change_time
FROM audit_log
WHERE table_name = 'TRIPS'
  AND modification_date >= SYSTIMESTAMP - 7
ORDER BY modification_date DESC;

-- ============================================================================
-- 6. Data Integrity Check - Orphaned Records
-- ============================================================================
PROMPT 
PROMPT Query 6: Data Integrity Check
PROMPT ========================================

-- Check for trips without ridership data
SELECT 'Trips without ridership' AS issue, COUNT(*) AS count
FROM trips t
WHERE t.trip_date >= SYSDATE - 7
  AND t.status = 'COMPLETED'
  AND NOT EXISTS (SELECT 1 FROM ridership r WHERE r.trip_id = t.trip_id)
UNION ALL
-- Check for trips without transactions
SELECT 'Trips without transactions', COUNT(*)
FROM trips t
WHERE t.trip_date >= SYSDATE - 7
  AND t.status = 'COMPLETED'
  AND NOT EXISTS (SELECT 1 FROM transactions tr WHERE tr.trip_id = t.trip_id);

-- ============================================================================
-- 7. Database Object Status
-- ============================================================================
PROMPT 
PROMPT Query 7: Database Objects Status
PROMPT ========================================

SELECT 
    object_type,
    COUNT(*) AS total_objects,
    COUNT(CASE WHEN status = 'VALID' THEN 1 END) AS valid_objects,
    COUNT(CASE WHEN status = 'INVALID' THEN 1 END) AS invalid_objects
FROM user_objects
WHERE object_type IN ('TABLE', 'PROCEDURE', 'FUNCTION', 'PACKAGE', 'TRIGGER', 'VIEW')
GROUP BY object_type
ORDER BY object_type;

-- ============================================================================
-- 8. Failed Constraint Violations (if logged)
-- ============================================================================
PROMPT 
PROMPT Query 8: Recent Validation Issues
PROMPT ========================================

-- Check ridership that might have exceeded capacity
SELECT 
    r.ridership_id,
    r.trip_id,
    r.occupancy_after,
    v.capacity,
    r.occupancy_after - v.capacity AS over_capacity
FROM ridership r
JOIN trips t ON r.trip_id = t.trip_id
JOIN vehicles v ON t.vehicle_id = v.vehicle_id
WHERE r.occupancy_after > v.capacity
  AND t.trip_date >= SYSDATE - 7;

-- ============================================================================
-- 9. Daily Audit Volume
-- ============================================================================
PROMPT 
PROMPT Query 9: Daily Audit Volume (Last 14 Days)
PROMPT ========================================

SELECT 
    TRUNC(modification_date) AS audit_date,
    COUNT(*) AS total_changes,
    COUNT(DISTINCT modified_by) AS unique_users,
    COUNT(DISTINCT table_name) AS tables_modified
FROM audit_log
WHERE modification_date >= SYSTIMESTAMP - 14
GROUP BY TRUNC(modification_date)
ORDER BY audit_date DESC;

-- ============================================================================
-- 10. System Health Check
-- ============================================================================
PROMPT 
PROMPT Query 10: System Health Summary
PROMPT ========================================

SELECT 'Total Routes' AS metric, COUNT(*) AS value FROM routes
UNION ALL
SELECT 'Active Routes', COUNT(*) FROM routes WHERE status = 'ACTIVE'
UNION ALL
SELECT 'Total Vehicles', COUNT(*) FROM vehicles
UNION ALL
SELECT 'Active Vehicles', COUNT(*) FROM vehicles WHERE status = 'ACTIVE'
UNION ALL
SELECT 'Active Drivers', COUNT(*) FROM drivers WHERE status = 'ACTIVE'
UNION ALL
SELECT 'Trips Today', COUNT(*) FROM trips WHERE trip_date = TRUNC(SYSDATE)
UNION ALL
SELECT 'Completed Trips Today', COUNT(*) FROM trips WHERE trip_date = TRUNC(SYSDATE) AND status = 'COMPLETED'
UNION ALL
SELECT 'Transactions Today', COUNT(*) FROM transactions WHERE TRUNC(transaction_time) = TRUNC(SYSDATE)
UNION ALL
SELECT 'Audit Records (7 days)', COUNT(*) FROM audit_log WHERE modification_date >= SYSTIMESTAMP - 7;

PROMPT 
PROMPT ========================================
PROMPT Audit Queries Complete!
PROMPT ========================================

-- End of script