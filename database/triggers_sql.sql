-- ============================================================================
-- Public Transport Demand Prediction System
-- Script: 04_triggers.sql
-- Description: Database triggers for audit logging and validation
-- Author: [Your Name]
-- Date: [Date]
-- ============================================================================

SET ECHO ON
SET SERVEROUTPUT ON

PROMPT ========================================
PROMPT Creating Database Triggers
PROMPT ========================================

-- ============================================================================
-- 1. AUDIT TRIGGER FOR ROUTES TABLE
-- ============================================================================
PROMPT Creating audit trigger for ROUTES...

CREATE OR REPLACE TRIGGER trg_audit_routes
AFTER INSERT OR UPDATE OR DELETE ON routes
FOR EACH ROW
DECLARE
    v_operation VARCHAR2(10);
    v_old_values CLOB;
    v_new_values CLOB;
BEGIN
    -- Determine operation type
    IF INSERTING THEN
        v_operation := 'INSERT';
        v_new_values := '{"route_id":' || :NEW.route_id || 
                       ',"route_name":"' || :NEW.route_name || 
                       '","status":"' || :NEW.status || '"}';
    ELSIF UPDATING THEN
        v_operation := 'UPDATE';
        v_old_values := '{"route_id":' || :OLD.route_id || 
                       ',"route_name":"' || :OLD.route_name || 
                       '","status":"' || :OLD.status || '"}';
        v_new_values := '{"route_id":' || :NEW.route_id || 
                       ',"route_name":"' || :NEW.route_name || 
                       '","status":"' || :NEW.status || '"}';
    ELSIF DELETING THEN
        v_operation := 'DELETE';
        v_old_values := '{"route_id":' || :OLD.route_id || 
                       ',"route_name":"' || :OLD.route_name || 
                       '","status":"' || :OLD.status || '"}';
    END IF;
    
    -- Insert audit record
    INSERT INTO audit_log (
        audit_id, table_name, operation_type, record_id,
        old_values, new_values, modified_by, session_info
    ) VALUES (
        seq_audit_log.NEXTVAL, 'ROUTES', v_operation,
        COALESCE(:NEW.route_id, :OLD.route_id),
        v_old_values, v_new_values, USER,
        'Session: ' || SYS_CONTEXT('USERENV', 'SESSIONID')
    );
END;
/

-- ============================================================================
-- 2. AUDIT TRIGGER FOR TRIPS TABLE
-- ============================================================================
PROMPT Creating audit trigger for TRIPS...

CREATE OR REPLACE TRIGGER trg_audit_trips
AFTER INSERT OR UPDATE OR DELETE ON trips
FOR EACH ROW
DECLARE
    v_operation VARCHAR2(10);
BEGIN
    IF INSERTING THEN
        v_operation := 'INSERT';
    ELSIF UPDATING THEN
        v_operation := 'UPDATE';
    ELSIF DELETING THEN
        v_operation := 'DELETE';
    END IF;
    
    INSERT INTO audit_log (
        audit_id, table_name, operation_type, record_id,
        modified_by, session_info
    ) VALUES (
        seq_audit_log.NEXTVAL, 'TRIPS', v_operation,
        COALESCE(:NEW.trip_id, :OLD.trip_id),
        USER, 'IP: ' || SYS_CONTEXT('USERENV', 'IP_ADDRESS')
    );
END;
/

-- ============================================================================
-- 3. VALIDATE RIDERSHIP CAPACITY
-- ============================================================================
PROMPT Creating validation trigger for RIDERSHIP...

CREATE OR REPLACE TRIGGER trg_validate_ridership
BEFORE INSERT OR UPDATE ON ridership
FOR EACH ROW
DECLARE
    v_capacity NUMBER;
BEGIN
    -- Get vehicle capacity for this trip
    SELECT v.capacity INTO v_capacity
    FROM trips t
    JOIN vehicles v ON t.vehicle_id = v.vehicle_id
    WHERE t.trip_id = :NEW.trip_id;
    
    -- Validate occupancy doesn't exceed capacity
    IF :NEW.occupancy_after > v_capacity THEN
        RAISE_APPLICATION_ERROR(-20001, 
            'Occupancy (' || :NEW.occupancy_after || 
            ') exceeds vehicle capacity (' || v_capacity || ')');
    END IF;
    
    -- Validate non-negative counts
    IF :NEW.boarding_count < 0 OR :NEW.alighting_count < 0 THEN
        RAISE_APPLICATION_ERROR(-20002, 'Passenger counts cannot be negative');
    END IF;
    
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20003, 'Trip or vehicle not found');
END;
/

-- ============================================================================
-- 4. AUTO-CALCULATE TRIP DELAY
-- ============================================================================
PROMPT Creating trigger to calculate trip delays...

CREATE OR REPLACE TRIGGER trg_calculate_delay
BEFORE INSERT OR UPDATE OF actual_departure, actual_arrival ON trips
FOR EACH ROW
DECLARE
    v_scheduled_departure TIMESTAMP;
BEGIN
    -- Only calculate if we have a schedule reference
    IF :NEW.schedule_id IS NOT NULL AND :NEW.actual_departure IS NOT NULL THEN
        -- Get scheduled departure time
        SELECT departure_time INTO v_scheduled_departure
        FROM schedules WHERE schedule_id = :NEW.schedule_id;
        
        -- Calculate delay in minutes
        :NEW.delay_minutes := ROUND(
            EXTRACT(DAY FROM (:NEW.actual_departure - v_scheduled_departure)) * 24 * 60 +
            EXTRACT(HOUR FROM (:NEW.actual_departure - v_scheduled_departure)) * 60 +
            EXTRACT(MINUTE FROM (:NEW.actual_departure - v_scheduled_departure))
        );
    END IF;
    
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        NULL; -- Schedule not found, skip delay calculation
END;
/

-- ============================================================================
-- 5. AUTO-UPDATE TRIP STATUS
-- ============================================================================
PROMPT Creating trigger to update trip status...

CREATE OR REPLACE TRIGGER trg_update_trip_status
BEFORE UPDATE OF actual_arrival ON trips
FOR EACH ROW
BEGIN
    -- If arrival time is set, mark as completed
    IF :NEW.actual_arrival IS NOT NULL THEN
        :NEW.status := 'COMPLETED';
    END IF;
END;
/

-- ============================================================================
-- 6. PREVENT DELETION OF ACTIVE ROUTES
-- ============================================================================
PROMPT Creating trigger to prevent deletion of active routes...

CREATE OR REPLACE TRIGGER trg_prevent_active_route_delete
BEFORE DELETE ON routes
FOR EACH ROW
DECLARE
    v_active_trips NUMBER;
BEGIN
    -- Check for trips scheduled in the future
    SELECT COUNT(*) INTO v_active_trips
    FROM trips
    WHERE route_id = :OLD.route_id
      AND trip_date >= TRUNC(SYSDATE)
      AND status IN ('SCHEDULED', 'IN_PROGRESS');
    
    IF v_active_trips > 0 THEN
        RAISE_APPLICATION_ERROR(-20004,
            'Cannot delete route with ' || v_active_trips || ' active/scheduled trips. ' ||
            'Set route status to INACTIVE instead.');
    END IF;
END;
/

-- ============================================================================
-- VERIFICATION
-- ============================================================================
PROMPT 
PROMPT ========================================
PROMPT Verifying trigger creation...
PROMPT ========================================

SELECT trigger_name, table_name, triggering_event, status
FROM user_triggers
WHERE trigger_name LIKE 'TRG_%'
ORDER BY trigger_name;

PROMPT 
PROMPT ========================================
PROMPT Triggers Created Successfully!
PROMPT Total Triggers: 6
PROMPT ========================================

-- End of script