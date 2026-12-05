SET SERVEROUTPUT ON;
-- Individual feature 5 (Farrell)

CREATE OR REPLACE PROCEDURE update_parking_status AS
    v_new_status NUMBER(1);
    v_ratio      NUMBER;
BEGIN
    DBMS_OUTPUT.PUT_LINE('--- Starting Parking Status Update ---');

    -- Loop through all parking lots
    FOR rec IN (SELECT p.facility_id, f.facility_name, p.capacity, p.spots_taken, p.status 
                FROM Parking_Lot p
                JOIN Facility f ON p.facility_id = f.facility_id) 
    LOOP
        -- Calculate occupancy ratio
        v_ratio := rec.spots_taken / rec.capacity;

        -- Determine new status based on logic provided
        IF rec.spots_taken >= rec.capacity THEN
            v_new_status := 3; -- Full (100% capacity)
        ELSIF v_ratio >= 0.90 THEN
            v_new_status := 4; -- Limited (90% - 99%)
        ELSE
            v_new_status := 1; -- Open (< 90%)
        END IF;

        -- Update the table
        UPDATE Parking_Lot
        SET status = v_new_status
        WHERE facility_id = rec.facility_id;

        -- Print output to show changes
        DBMS_OUTPUT.PUT_LINE('Facility: ' || rec.facility_name || ' (ID: ' || rec.facility_id || ')');
        DBMS_OUTPUT.PUT_LINE('   > Capacity: ' || rec.spots_taken || '/' || rec.capacity);
        
        IF v_new_status != rec.status THEN
            DBMS_OUTPUT.PUT_LINE('   > STATUS CHANGE: Updated from ' || rec.status || ' to ' || v_new_status);
        ELSE
            DBMS_OUTPUT.PUT_LINE('   > Status remains: ' || v_new_status);
        END IF;
        
        DBMS_OUTPUT.PUT_LINE('--------------------------------------');
        
    END LOOP;
    
    COMMIT; -- Save changes
    DBMS_OUTPUT.PUT_LINE('--- Update Complete ---');
END;
/

--inserts for test cases
-- Test park
INSERT INTO Park (park_id, park_name, address, state, zipcode)
VALUES (900010, 'Status Test Park F5', '100 Status Way', 'MD', '21050');

-- Facilities for status testing
INSERT INTO Facility (facility_id, facility_name, park_id, facility_type,
                      facility_daily_price, child_price, cancellation_fee)
VALUES (920001, 'F5 Full Lot', 900010, 4, 20, 5, 2);

INSERT INTO Facility (facility_id, facility_name, park_id, facility_type,
                      facility_daily_price, child_price, cancellation_fee)
VALUES (920002, 'F5 Limited Lot', 900010, 4, 20, 5, 2);

INSERT INTO Facility (facility_id, facility_name, park_id, facility_type,
                      facility_daily_price, child_price, cancellation_fee)
VALUES (920003, 'F5 Open Lot', 900010, 4, 20, 5, 2);

INSERT INTO Facility (facility_id, facility_name, park_id, facility_type,
                      facility_daily_price, child_price, cancellation_fee)
VALUES (920004, 'F5 Already Limited Lot', 900010, 4, 20, 5, 2);

-- Parking_Lot rows:
-- 920001: should become FULL (3)
-- 920002: should become LIMITED (4)
-- 920003: should remain OPEN (1)
-- 920004: already LIMITED and should stay LIMITED (4)
INSERT INTO Parking_Lot (facility_id, capacity, spots_taken, status)
VALUES (920001, 100, 100, 1);   
INSERT INTO Parking_Lot (facility_id, capacity, spots_taken, status)
VALUES (920002, 100, 95, 1);   
INSERT INTO Parking_Lot (facility_id, capacity, spots_taken, status)
VALUES (920003, 100, 50, 1);    -- 50% full, stays open

INSERT INTO Parking_Lot (facility_id, capacity, spots_taken, status)
VALUES (920004, 100, 90, 4);    -- 90% full, already limited


-- Testing Individual feature 5 (Farrell)
SET SERVEROUTPUT ON;

-- Check current status values for the test lots (BEFORE)
SELECT f.facility_id,
       f.facility_name,
       p.capacity,
       p.spots_taken,
       p.status
FROM Facility f
JOIN Parking_Lot p ON f.facility_id = p.facility_id
WHERE f.facility_id IN (920001, 920002, 920003, 920004)
ORDER BY f.facility_id;

-- Run the procedure
BEGIN
    update_parking_status;
END;
/

-- Check status values for the test lots (AFTER)
SELECT f.facility_id,
       f.facility_name,
       p.capacity,
       p.spots_taken,
       p.status
FROM Facility f
JOIN Parking_Lot p ON f.facility_id = p.facility_id
WHERE f.facility_id IN (920001, 920002, 920003, 920004)
ORDER BY f.facility_id;

--should show 



-- group feature codes
