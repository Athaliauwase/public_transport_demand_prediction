-- ============================================================================
-- Public Transport Demand Prediction System
-- Script: 03_pkg_transport_analytics.sql
-- Description: Complete analytics package with procedures, functions, cursors
-- Author: [Your Name]
-- Date: [Date]
-- ============================================================================

SET ECHO ON
SET SERVEROUTPUT ON SIZE UNLIMITED

PROMPT ========================================
PROMPT Creating Transport Analytics Package
PROMPT ========================================

-- ============================================================================
-- PACKAGE SPECIFICATION
-- ============================================================================
CREATE OR REPLACE PACKAGE pkg_transport_analytics AS
    
    -- ========================================================================
    -- CURSOR DECLARATIONS
    -- ========================================================================
    
    -- Cursor to get peak hours for a route
    CURSOR cur_peak_hours(p_route_id NUMBER, p_start_date DATE, p_end_date DATE) IS
        SELECT 
            EXTRACT(HOUR FROM r.timestamp) AS hour_of_day,
            ROUND(AVG(r.boarding_count), 2) AS avg_boarding,
            ROUND(AVG(r.alighting_count), 2) AS avg_alighting,
            COUNT(DISTINCT t.trip_id) AS trip_count,
            SUM(r.boarding_count) AS total_boarding
        FROM ridership r
        JOIN trips t ON r.trip_id = t.trip_id
        WHERE t.route_id = p_route_id
          AND t.trip_date BETWEEN p_start_date AND p_end_date
        GROUP BY EXTRACT(HOUR FROM r.timestamp)
        ORDER BY avg_boarding DESC;
    
    -- ========================================================================
    -- PROCEDURE DECLARATIONS
    -- ========================================================================
    
    -- Analyze peak hours for a route
    PROCEDURE calculate_peak_hours(
        p_route_id IN NUMBER,
        p_start_date IN DATE DEFAULT SYSDATE - 30,
        p_end_date IN DATE DEFAULT SYSDATE
    );
    
    -- Generate comprehensive route performance report
    PROCEDURE generate_route_report(
        p_route_id IN NUMBER,
        p_start_date IN DATE DEFAULT SYSDATE - 7,
        p_end_date IN DATE DEFAULT SYSDATE
    );
    
    -- Load ridership data with validation
    PROCEDURE load_ridership_data(
        p_trip_id IN NUMBER,
        p_stop_id IN NUMBER,
        p_boarding IN NUMBER,
        p_alighting IN NUMBER
    );
    
    -- Update trip status based on timing
    PROCEDURE update_trip_status(p_trip_id IN NUMBER);
    
    -- Calculate route efficiency metrics
    PROCEDURE calculate_route_efficiency(
        p_route_id IN NUMBER,
        p_date IN DATE DEFAULT SYSDATE
    );
    
    -- Archive old completed trips
    PROCEDURE archive_old_trips(p_days_old IN NUMBER DEFAULT 365);
    
    -- Display all routes with summary stats
    PROCEDURE show_all_routes_summary;
    
    -- ========================================================================
    -- FUNCTION DECLARATIONS
    -- ========================================================================
    
    -- Get route efficiency percentage
    FUNCTION get_route_efficiency(
        p_route_id IN NUMBER,
        p_date IN DATE DEFAULT SYSDATE
    ) RETURN NUMBER;
    
    -- Calculate average occupancy rate
    FUNCTION calculate_occupancy_rate(
        p_trip_id IN NUMBER
    ) RETURN NUMBER;
    
    -- Predict demand based on historical data
    FUNCTION predict_demand(
        p_route_id IN NUMBER,
        p_hour IN NUMBER,
        p_day_type IN VARCHAR2 DEFAULT 'WEEKDAY'
    ) RETURN NUMBER;
    
    -- Get revenue per kilometer
    FUNCTION get_revenue_per_km(
        p_route_id IN NUMBER,
        p_start_date IN DATE DEFAULT SYSDATE - 7,
        p_end_date IN DATE DEFAULT SYSDATE
    ) RETURN NUMBER;
    
    -- Calculate on-time performance percentage
    FUNCTION calculate_ontime_performance(
        p_route_id IN NUMBER,
        p_start_date IN DATE DEFAULT SYSDATE - 30,
        p_end_date IN DATE DEFAULT SYSDATE
    ) RETURN NUMBER;
    
    -- Get busiest stop for a route
    FUNCTION get_busiest_stop(p_route_id IN NUMBER) RETURN VARCHAR2;
    
END pkg_transport_analytics;
/

-- ============================================================================
-- PACKAGE BODY
-- ============================================================================
CREATE OR REPLACE PACKAGE BODY pkg_transport_analytics AS
    
    -- ========================================================================
    -- PROCEDURES IMPLEMENTATION
    -- ========================================================================
    
    -- ------------------------------------------------------------------------
    -- CALCULATE_PEAK_HOURS: Analyze ridership patterns by hour
    -- ------------------------------------------------------------------------
    PROCEDURE calculate_peak_hours(
        p_route_id IN NUMBER,
        p_start_date IN DATE DEFAULT SYSDATE - 30,
        p_end_date IN DATE DEFAULT SYSDATE
    ) IS
        v_route_name VARCHAR2(100);
        v_count NUMBER := 0;
    BEGIN
        -- Get route name
        SELECT route_name INTO v_route_name 
        FROM routes WHERE route_id = p_route_id;
        
        DBMS_OUTPUT.PUT_LINE('========================================');
        DBMS_OUTPUT.PUT_LINE('PEAK HOURS ANALYSIS');
        DBMS_OUTPUT.PUT_LINE('========================================');
        DBMS_OUTPUT.PUT_LINE('Route: ' || v_route_name || ' (ID: ' || p_route_id || ')');
        DBMS_OUTPUT.PUT_LINE('Period: ' || TO_CHAR(p_start_date, 'YYYY-MM-DD') || 
                            ' to ' || TO_CHAR(p_end_date, 'YYYY-MM-DD'));
        DBMS_OUTPUT.PUT_LINE('----------------------------------------');
        DBMS_OUTPUT.PUT_LINE('Hour | Avg Boarding | Avg Alighting | Total | Trips');
        DBMS_OUTPUT.PUT_LINE('----------------------------------------');
        
        -- Use cursor to fetch peak hours
        FOR rec IN cur_peak_hours(p_route_id, p_start_date, p_end_date) LOOP
            DBMS_OUTPUT.PUT_LINE(
                LPAD(rec.hour_of_day, 4) || ' | ' ||
                LPAD(rec.avg_boarding, 12) || ' | ' ||
                LPAD(rec.avg_alighting, 13) || ' | ' ||
                LPAD(rec.total_boarding, 5) || ' | ' ||
                LPAD(rec.trip_count, 5)
            );
            v_count := v_count + 1;
        END LOOP;
        
        IF v_count = 0 THEN
            DBMS_OUTPUT.PUT_LINE('No ridership data found for specified period.');
        END IF;
        
        DBMS_OUTPUT.PUT_LINE('========================================');
        
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            DBMS_OUTPUT.PUT_LINE('Error: Route not found');
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
            RAISE;
    END calculate_peak_hours;
    
    -- ------------------------------------------------------------------------
    -- GENERATE_ROUTE_REPORT: Comprehensive route performance metrics
    -- ------------------------------------------------------------------------
    PROCEDURE generate_route_report(
        p_route_id IN NUMBER,
        p_start_date IN DATE DEFAULT SYSDATE - 7,
        p_end_date IN DATE DEFAULT SYSDATE
    ) IS
        v_route_name VARCHAR2(100);
        v_route_type VARCHAR2(20);
        v_distance NUMBER;
        v_total_trips NUMBER;
        v_total_ridership NUMBER;
        v_avg_occupancy NUMBER;
        v_total_revenue NUMBER;
        v_on_time_pct NUMBER;
        v_efficiency NUMBER;
    BEGIN
        -- Get route info
        SELECT route_name, route_type, distance_km
        INTO v_route_name, v_route_type, v_distance
        FROM routes WHERE route_id = p_route_id;
        
        -- Calculate metrics
        SELECT 
            COUNT(DISTINCT t.trip_id),
            NVL(SUM(r.boarding_count), 0),
            ROUND(AVG(r.occupancy_after), 2)
        INTO v_total_trips, v_total_ridership, v_avg_occupancy
        FROM trips t
        LEFT JOIN ridership r ON t.trip_id = r.trip_id
        WHERE t.route_id = p_route_id
          AND t.trip_date BETWEEN p_start_date AND p_end_date;
        
        -- Get revenue
        v_total_revenue := get_revenue_per_km(p_route_id, p_start_date, p_end_date) * v_distance;
        
        -- Get on-time performance
        v_on_time_pct := calculate_ontime_performance(p_route_id, p_start_date, p_end_date);
        
        -- Get efficiency
        v_efficiency := get_route_efficiency(p_route_id, p_end_date);
        
        -- Display report
        DBMS_OUTPUT.PUT_LINE('========================================');
        DBMS_OUTPUT.PUT_LINE('ROUTE PERFORMANCE REPORT');
        DBMS_OUTPUT.PUT_LINE('========================================');
        DBMS_OUTPUT.PUT_LINE('Route: ' || v_route_name);
        DBMS_OUTPUT.PUT_LINE('Type: ' || v_route_type);
        DBMS_OUTPUT.PUT_LINE('Distance: ' || v_distance || ' km');
        DBMS_OUTPUT.PUT_LINE('Period: ' || TO_CHAR(p_start_date, 'YYYY-MM-DD') || 
                            ' to ' || TO_CHAR(p_end_date, 'YYYY-MM-DD'));
        DBMS_OUTPUT.PUT_LINE('----------------------------------------');
        DBMS_OUTPUT.PUT_LINE('OPERATIONAL METRICS:');
        DBMS_OUTPUT.PUT_LINE('  Total Trips: ' || v_total_trips);
        DBMS_OUTPUT.PUT_LINE('  Total Ridership: ' || v_total_ridership);
        DBMS_OUTPUT.PUT_LINE('  Average Occupancy: ' || NVL(v_avg_occupancy, 0) || ' passengers');
        DBMS_OUTPUT.PUT_LINE('  On-Time Performance: ' || NVL(v_on_time_pct, 0) || '%');
        DBMS_OUTPUT.PUT_LINE('----------------------------------------');
        DBMS_OUTPUT.PUT_LINE('FINANCIAL METRICS:');
        DBMS_OUTPUT.PUT_LINE('  Total Revenue: ' || ROUND(v_total_revenue, 2) || ' RWF');
        DBMS_OUTPUT.PUT_LINE('  Revenue per Trip: ' || ROUND(v_total_revenue / GREATEST(v_total_trips, 1), 2) || ' RWF');
        DBMS_OUTPUT.PUT_LINE('----------------------------------------');
        DBMS_OUTPUT.PUT_LINE('EFFICIENCY:');
        DBMS_OUTPUT.PUT_LINE('  Route Efficiency: ' || NVL(v_efficiency, 0) || '%');
        DBMS_OUTPUT.PUT_LINE('  Busiest Stop: ' || get_busiest_stop(p_route_id));
        DBMS_OUTPUT.PUT_LINE('========================================');
        
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            DBMS_OUTPUT.PUT_LINE('Error: Route not found');
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
            RAISE;
    END generate_route_report;
    
    -- ------------------------------------------------------------------------
    -- LOAD_RIDERSHIP_DATA: Batch load with validation
    -- ------------------------------------------------------------------------
    PROCEDURE load_ridership_data(
        p_trip_id IN NUMBER,
        p_stop_id IN NUMBER,
        p_boarding IN NUMBER,
        p_alighting IN NUMBER
    ) IS
        v_vehicle_capacity NUMBER;
        v_prev_occupancy NUMBER := 0;
        v_new_occupancy NUMBER;
    BEGIN
        -- Get vehicle capacity
        SELECT v.capacity INTO v_vehicle_capacity
        FROM trips t
        JOIN vehicles v ON t.vehicle_id = v.vehicle_id
        WHERE t.trip_id = p_trip_id;
        
        -- Get previous occupancy
        BEGIN
            SELECT occupancy_after INTO v_prev_occupancy
            FROM ridership
            WHERE trip_id = p_trip_id
            ORDER BY timestamp DESC
            FETCH FIRST 1 ROW ONLY;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                v_prev_occupancy := 0;
        END;
        
        -- Calculate new occupancy
        v_new_occupancy := v_prev_occupancy + p_boarding - p_alighting;
        
        -- Validate capacity
        IF v_new_occupancy > v_vehicle_capacity THEN
            RAISE_APPLICATION_ERROR(-20001, 
                'Capacity exceeded: ' || v_new_occupancy || ' > ' || v_vehicle_capacity);
        END IF;
        
        IF v_new_occupancy < 0 THEN
            RAISE_APPLICATION_ERROR(-20002, 'Invalid occupancy: Cannot be negative');
        END IF;
        
        -- Insert data
        INSERT INTO ridership (
            ridership_id, trip_id, stop_id, boarding_count, 
            alighting_count, timestamp, occupancy_after, recorded_by
        ) VALUES (
            seq_ridership.NEXTVAL, p_trip_id, p_stop_id, p_boarding,
            p_alighting, SYSTIMESTAMP, v_new_occupancy, 'BATCH_LOAD'
        );
        
        COMMIT;
        DBMS_OUTPUT.PUT_LINE('Success: Data loaded for Trip ' || p_trip_id || 
                            ', Occupancy: ' || v_new_occupancy);
        
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20003, 'Trip or vehicle not found');
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END load_ridership_data;
    
    -- ------------------------------------------------------------------------
    -- UPDATE_TRIP_STATUS: Auto-update based on timestamps
    -- ------------------------------------------------------------------------
    PROCEDURE update_trip_status(p_trip_id IN NUMBER) IS
        v_status VARCHAR2(20);
        v_actual_departure TIMESTAMP;
        v_actual_arrival TIMESTAMP;
    BEGIN
        SELECT actual_departure, actual_arrival, status
        INTO v_actual_departure, v_actual_arrival, v_status
        FROM trips WHERE trip_id = p_trip_id;
        
        IF v_actual_arrival IS NOT NULL THEN
            v_status := 'COMPLETED';
        ELSIF v_actual_departure IS NOT NULL AND v_actual_departure <= SYSTIMESTAMP THEN
            v_status := 'IN_PROGRESS';
        ELSE
            v_status := 'SCHEDULED';
        END IF;
        
        UPDATE trips SET status = v_status WHERE trip_id = p_trip_id;
        COMMIT;
        
        DBMS_OUTPUT.PUT_LINE('Trip ' || p_trip_id || ' status: ' || v_status);
        
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20004, 'Trip not found');
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END update_trip_status;
    
    -- ------------------------------------------------------------------------
    -- CALCULATE_ROUTE_EFFICIENCY: Detailed efficiency analysis
    -- ------------------------------------------------------------------------
    PROCEDURE calculate_route_efficiency(
        p_route_id IN NUMBER,
        p_date IN DATE DEFAULT SYSDATE
    ) IS
        v_route_name VARCHAR2(100);
        v_efficiency NUMBER;
        v_revenue_per_km NUMBER;
    BEGIN
        SELECT route_name INTO v_route_name FROM routes WHERE route_id = p_route_id;
        
        v_efficiency := get_route_efficiency(p_route_id, p_date);
        v_revenue_per_km := get_revenue_per_km(p_route_id, p_date, p_date);
        
        DBMS_OUTPUT.PUT_LINE('========================================');
        DBMS_OUTPUT.PUT_LINE('ROUTE EFFICIENCY ANALYSIS');
        DBMS_OUTPUT.PUT_LINE('========================================');
        DBMS_OUTPUT.PUT_LINE('Route: ' || v_route_name);
        DBMS_OUTPUT.PUT_LINE('Date: ' || TO_CHAR(p_date, 'YYYY-MM-DD'));
        DBMS_OUTPUT.PUT_LINE('Efficiency: ' || v_efficiency || '%');
        DBMS_OUTPUT.PUT_LINE('Revenue/KM: ' || v_revenue_per_km || ' RWF');
        DBMS_OUTPUT.PUT_LINE('========================================');
        
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            DBMS_OUTPUT.PUT_LINE('Error: Route not found or no data');
        WHEN OTHERS THEN
            RAISE;
    END calculate_route_efficiency;
    
    -- ------------------------------------------------------------------------
    -- ARCHIVE_OLD_TRIPS: Cleanup old data
    -- ------------------------------------------------------------------------
    PROCEDURE archive_old_trips(p_days_old IN NUMBER DEFAULT 365) IS
        v_archive_date DATE;
        v_count NUMBER := 0;
    BEGIN
        v_archive_date := SYSDATE - p_days_old;
        
        SELECT COUNT(*) INTO v_count
        FROM trips
        WHERE trip_date < v_archive_date AND status = 'COMPLETED';
        
        DBMS_OUTPUT.PUT_LINE('Trips to archive: ' || v_count);
        DBMS_OUTPUT.PUT_LINE('Cutoff date: ' || TO_CHAR(v_archive_date, 'YYYY-MM-DD'));
        
        IF v_count > 0 THEN
            DBMS_OUTPUT.PUT_LINE('Archive process would run here.');
        END IF;
        
    EXCEPTION
        WHEN OTHERS THEN
            RAISE;
    END archive_old_trips;
    
    -- ------------------------------------------------------------------------
    -- SHOW_ALL_ROUTES_SUMMARY: Display all routes with stats
    -- ------------------------------------------------------------------------
    PROCEDURE show_all_routes_summary IS
    BEGIN
        DBMS_OUTPUT.PUT_LINE('========================================');
        DBMS_OUTPUT.PUT_LINE('ALL ROUTES SUMMARY');
        DBMS_OUTPUT.PUT_LINE('========================================');
        
        FOR rec IN (
            SELECT 
                r.route_id,
                r.route_name,
                r.route_type,
                r.distance_km,
                r.status,
                COUNT(DISTINCT t.trip_id) AS total_trips,
                NVL(SUM(rd.boarding_count), 0) AS total_ridership
            FROM routes r
            LEFT JOIN trips t ON r.route_id = t.route_id 
                AND t.trip_date >= SYSDATE - 7
            LEFT JOIN ridership rd ON t.trip_id = rd.trip_id
            GROUP BY r.route_id, r.route_name, r.route_type, r.distance_km, r.status
            ORDER BY total_ridership DESC
        ) LOOP
            DBMS_OUTPUT.PUT_LINE(
                'ID: ' || rec.route_id || ' | ' ||
                rec.route_name || ' (' || rec.route_type || ') | ' ||
                rec.distance_km || 'km | ' ||
                'Trips: ' || rec.total_trips || ' | ' ||
                'Ridership: ' || rec.total_ridership || ' | ' ||
                'Status: ' || rec.status
            );
        END LOOP;
        
        DBMS_OUTPUT.PUT_LINE('========================================');
    END show_all_routes_summary;
    
    -- ========================================================================
    -- FUNCTIONS IMPLEMENTATION
    -- ========================================================================
    
    -- ------------------------------------------------------------------------
    -- GET_ROUTE_EFFICIENCY: Calculate efficiency percentage
    -- ------------------------------------------------------------------------
    FUNCTION get_route_efficiency(
        p_route_id IN NUMBER,
        p_date IN DATE DEFAULT SYSDATE
    ) RETURN NUMBER IS
        v_total_capacity NUMBER := 0;
        v_total_ridership NUMBER := 0;
        v_efficiency NUMBER;
    BEGIN
        SELECT 
            SUM(v.capacity),
            NVL(SUM(r.boarding_count), 0)
        INTO v_total_capacity, v_total_ridership
        FROM trips t
        JOIN vehicles v ON t.vehicle_id = v.vehicle_id
        LEFT JOIN ridership r ON t.trip_id = r.trip_id
        WHERE t.route_id = p_route_id
          AND t.trip_date = p_date;
        
        IF v_total_capacity > 0 THEN
            v_efficiency := ROUND((v_total_ridership / v_total_capacity) * 100, 2);
        ELSE
            v_efficiency := 0;
        END IF;
        
        RETURN v_efficiency;
        
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN 0;
        WHEN OTHERS THEN
            RETURN 0;
    END get_route_efficiency;
    
    -- ------------------------------------------------------------------------
    -- CALCULATE_OCCUPANCY_RATE: Average occupancy for a trip
    -- ------------------------------------------------------------------------
    FUNCTION calculate_occupancy_rate(p_trip_id IN NUMBER) RETURN NUMBER IS
        v_avg_occupancy NUMBER;
        v_capacity NUMBER;
        v_rate NUMBER;
    BEGIN
        SELECT v.capacity INTO v_capacity
        FROM trips t
        JOIN vehicles v ON t.vehicle_id = v.vehicle_id
        WHERE t.trip_id = p_trip_id;
        
        SELECT AVG(occupancy_after) INTO v_avg_occupancy
        FROM ridership WHERE trip_id = p_trip_id;
        
        v_rate := ROUND((v_avg_occupancy / v_capacity) * 100, 2);
        RETURN v_rate;
        
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN 0;
        WHEN OTHERS THEN
            RETURN 0;
    END calculate_occupancy_rate;
    
    -- ------------------------------------------------------------------------
    -- PREDICT_DEMAND: Simple historical average prediction
    -- ------------------------------------------------------------------------
    FUNCTION predict_demand(
        p_route_id IN NUMBER,
        p_hour IN NUMBER,
        p_day_type IN VARCHAR2 DEFAULT 'WEEKDAY'
    ) RETURN NUMBER IS
        v_predicted NUMBER;
    BEGIN
        SELECT ROUND(AVG(r.boarding_count), 0)
        INTO v_predicted
        FROM ridership r
        JOIN trips t ON r.trip_id = t.trip_id
        JOIN schedules s ON t.schedule_id = s.schedule_id
        WHERE t.route_id = p_route_id
          AND EXTRACT(HOUR FROM r.timestamp) = p_hour
          AND s.day_type = p_day_type
          AND t.trip_date >= SYSDATE - 30;
        
        RETURN NVL(v_predicted, 0);
        
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN 0;
        WHEN OTHERS THEN
            RETURN 0;
    END predict_demand;
    
    -- ------------------------------------------------------------------------
    -- GET_REVENUE_PER_KM: Revenue efficiency metric
    -- ------------------------------------------------------------------------
    FUNCTION get_revenue_per_km(
        p_route_id IN NUMBER,
        p_start_date IN DATE DEFAULT SYSDATE - 7,
        p_end_date IN DATE DEFAULT SYSDATE
    ) RETURN NUMBER IS
        v_revenue NUMBER;
        v_distance NUMBER;
        v_revenue_per_km NUMBER;
    BEGIN
        SELECT distance_km INTO v_distance FROM routes WHERE route_id = p_route_id;
        
        SELECT NVL(SUM(tr.amount), 0) INTO v_revenue
        FROM transactions tr
        JOIN trips t ON tr.trip_id = t.trip_id
        WHERE t.route_id = p_route_id
          AND t.trip_date BETWEEN p_start_date AND p_end_date;
        
        v_revenue_per_km := ROUND(v_revenue / GREATEST(v_distance, 1), 2);
        RETURN v_revenue_per_km;
        
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN 0;
        WHEN OTHERS THEN
            RETURN 0;
    END get_revenue_per_km;
    
    -- ------------------------------------------------------------------------
    -- CALCULATE_ONTIME_PERFORMANCE: Percentage of on-time trips
    -- ------------------------------------------------------------------------
    FUNCTION calculate_ontime_performance(
        p_route_id IN NUMBER,
        p_start_date IN DATE DEFAULT SYSDATE - 30,
        p_end_date IN DATE DEFAULT SYSDATE
    ) RETURN NUMBER IS
        v_ontime_pct NUMBER;
    BEGIN
        SELECT ROUND(
            COUNT(CASE WHEN ABS(NVL(delay_minutes, 0)) <= 5 THEN 1 END) * 100.0 / 
            GREATEST(COUNT(*), 1), 2
        )
        INTO v_ontime_pct
        FROM trips
        WHERE route_id = p_route_id
          AND trip_date BETWEEN p_start_date AND p_end_date
          AND status = 'COMPLETED';
        
        RETURN NVL(v_ontime_pct, 0);
        
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN 0;
        WHEN OTHERS THEN
            RETURN 0;
    END calculate_ontime_performance;
    
    -- ------------------------------------------------------------------------
    -- GET_BUSIEST_STOP: Find stop with highest boarding
    -- ------------------------------------------------------------------------
    FUNCTION get_busiest_stop(p_route_id IN NUMBER) RETURN VARCHAR2 IS
        v_stop_name VARCHAR2(100);
    BEGIN
        SELECT s.stop_name INTO v_stop_name
        FROM (
            SELECT r.stop_id, SUM(r.boarding_count) AS total_boarding
            FROM ridership r
            JOIN trips t ON r.trip_id = t.trip_id
            WHERE t.route_id = p_route_id
            GROUP BY r.stop_id
            ORDER BY total_boarding DESC
            FETCH FIRST 1 ROW ONLY
        ) busiest
        JOIN stops s ON busiest.stop_id = s.stop_id;
        
        RETURN v_stop_name;
        
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN 'N/A';
        WHEN OTHERS THEN
            RETURN 'Error';
    END get_busiest_stop;
    
END pkg_transport_analytics;
/

-- ============================================================================
-- VERIFICATION
-- ============================================================================
PROMPT 
PROMPT ========================================
PROMPT Verifying package creation...
PROMPT ========================================

SELECT object_name, object_type, status
FROM user_objects
WHERE object_name = 'PKG_TRANSPORT_ANALYTICS'
ORDER BY object_type;

PROMPT 
PROMPT ========================================
PROMPT Package Created Successfully!
PROMPT Package includes:
PROMPT   - 1 Cursor (cur_peak_hours)
PROMPT   - 7 Procedures
PROMPT   - 6 Functions
PROMPT ========================================

-- End of script