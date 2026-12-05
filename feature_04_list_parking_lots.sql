SET SERVEROUTPUT ON;
-- Individual feature 4 (Lukas)


CREATE OR REPLACE FUNCTION list_parking_lots_by_park (
    p_park_name IN VARCHAR2
) RETURN BOOLEAN
IS
    v_park_id   Park.park_id%TYPE;
    v_found     BOOLEAN := FALSE;
BEGIN
    --Check park exists
    BEGIN
        SELECT park_id
        INTO v_park_id
        FROM Park
        WHERE park_name = p_park_name;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            DBMS_OUTPUT.PUT_LINE('No such park');
            RETURN FALSE;
    END;

    --print parking lots that are open
    FOR rec IN (
        SELECT f.facility_name,
               p.status,
               p.capacity,
               p.spots_taken
        FROM Facility f
        JOIN Parking_Lot p
          ON f.facility_id = p.facility_id
        WHERE f.park_id = v_park_id
          AND p.spots_taken < p.capacity
    )
    LOOP
        v_found := TRUE;

        DBMS_OUTPUT.PUT_LINE(
            'Parking Lot: ' || rec.facility_name ||
            ' | Status: ' ||
            CASE rec.status
                WHEN 1 THEN 'open'
                WHEN 2 THEN 'closed'
                WHEN 3 THEN 'full'
                WHEN 4 THEN 'limited'
            END ||
            ' | Spots available: ' || (rec.capacity - rec.spots_taken)
        );
    END LOOP;

    --no parking lots availbe 
    IF NOT v_found THEN
        DBMS_OUTPUT.PUT_LINE('No parking lots with available spots in this park.');
        RETURN FALSE;
    END IF;

    RETURN TRUE;
END;
/

--park has free spaces
INSERT INTO Park (park_id, park_name, address, state, zipcode)
VALUES (900001, 'Test Free Park HV', '1 High Value Way', 'Maryland', '21043');

INSERT INTO Facility (facility_id, facility_name, park_id, facility_type,
                      facility_daily_price, child_price, cancellation_fee)
VALUES (910001, 'Main Test Lot HV', 900001, 4, 20.00, 5.00, 2.00);

INSERT INTO Parking_Lot (facility_id, capacity, spots_taken, status)
VALUES (910001, 200, 50, 1);  


--park exists no free spaces
INSERT INTO Park (park_id, park_name, address, state, zipcode)
VALUES (900002, 'Full Park HV', '9 High Full St', 'MD', '21044');

INSERT INTO Facility (facility_id, facility_name, park_id, facility_type,
                      facility_daily_price, child_price, cancellation_fee)
VALUES (910002, 'Full Lot A HV', 900002, 4, 20, 5, 2);

INSERT INTO Parking_Lot (facility_id, capacity, spots_taken, status)
VALUES (910002, 100, 100, 3);  


--show parking lots
SELECT * FROM Parking_lot;




-- Calling Feature 4
SET SERVEROUTPUT ON;
DECLARE
    v_result BOOLEAN;
BEGIN
    DBMS_OUTPUT.PUT_LINE('--- Test Case 1: Valid park with free parking lots ---');
    v_result := list_parking_lots_by_park('Test Free Park HV');
    DBMS_OUTPUT.PUT_LINE('Returned: ' ||
                         CASE WHEN v_result THEN 'TRUE' ELSE 'FALSE' END);
    DBMS_OUTPUT.PUT_LINE('');

    DBMS_OUTPUT.PUT_LINE('--- Test Case 2: Park does NOT exist ---');
    v_result := list_parking_lots_by_park('Fake Park HV');
    DBMS_OUTPUT.PUT_LINE('Returned: ' ||
                         CASE WHEN v_result THEN 'TRUE' ELSE 'FALSE' END);
    DBMS_OUTPUT.PUT_LINE('');

    DBMS_OUTPUT.PUT_LINE('--- Test Case 3: Park exists but NO free parking lots ---');
    v_result := list_parking_lots_by_park('Full Park HV');
    DBMS_OUTPUT.PUT_LINE('Returned: ' ||
                         CASE WHEN v_result THEN 'TRUE' ELSE 'FALSE' END);
END;
/
