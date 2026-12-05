SET SERVEROUTPUT ON;
-- feature 6 

set serveroutput on;
CREATE OR REPLACE PROCEDURE list_available_campsites (
    p_park_name   IN Park.park_name%TYPE,
    p_start_date  IN VARCHAR2,   
    p_end_date    IN VARCHAR2,   
    p_num_people  IN NUMBER
) AS
    v_park_id       Park.park_id%TYPE;
    v_start_date    DATE;
    v_end_date      DATE;
    v_count         NUMBER;
    v_any_available BOOLEAN := FALSE;
BEGIN
    -- 1) Convert and validate dates
    BEGIN
        v_start_date := TO_DATE(p_start_date, 'YYYY-MM-DD');
        v_end_date   := TO_DATE(p_end_date,   'YYYY-MM-DD');
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('Invalid date input.');
            RETURN;
    END;

    IF v_start_date >= v_end_date THEN
        DBMS_OUTPUT.PUT_LINE('Invalid date range.');
        RETURN;
    END IF;

    -- 1) Check if park exists

    BEGIN
        SELECT park_id
        INTO v_park_id
        FROM Park
        WHERE park_name = p_park_name;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            DBMS_OUTPUT.PUT_LINE('No such park.');
            RETURN;
    END;

    -- 2) Check if there is ANY campsite in this park
    --    with enough capacity for p_num_people
  
    SELECT COUNT(*)
    INTO v_count
    FROM Facility f
    JOIN Campsite c
      ON c.facility_id = f.facility_id
    WHERE f.park_id = v_park_id
      AND c.max_people >= p_num_people;

    IF v_count = 0 THEN
        DBMS_OUTPUT.PUT_LINE('No matches found');
        RETURN;
    END IF;

    --- 3) For each such campsite, check for conflicting reservations
    FOR rec IN (
        SELECT f.facility_id,
               f.facility_name,
               c.max_people
        FROM Facility f
        JOIN Campsite c
          ON c.facility_id = f.facility_id
        WHERE f.park_id = v_park_id
          AND c.max_people >= p_num_people
    )
    LOOP
        --- Count conflicts:
        SELECT COUNT(*)
        INTO v_count
        FROM Transaction t
        WHERE t.facility_id = rec.facility_id
          AND t.transaction_type = 2
          AND t.status <> 3
          AND v_start_date < (TRUNC(t.start_time) + t.number_of_days)
          AND TRUNC(t.start_time) < v_end_date;

        -- If no conflict, this campsite is available
        IF v_count = 0 THEN
            v_any_available := TRUE;

            DBMS_OUTPUT.PUT_LINE(
                'Campsite: ' || rec.facility_name ||
                ' | Max people: ' || rec.max_people
            );
        END IF;
    END LOOP;

    -- 4) If all conflicting, print 'No matches'

    IF NOT v_any_available THEN
        DBMS_OUTPUT.PUT_LINE('No matches');
    END IF;
END;
/


--Testing group feature 6
   
Select * from park;
select * from facility;
select * from campsite;
-- Regular case: park exist enoug capacity
BEGIN
    list_available_campsites(
        p_park_name  => 'Yellowstone National Park',
        p_start_date => '2024-02-20',
        p_end_date   => '2024-02-25',
        p_num_people => 4
    );
END;
/

select * from park;
  -- Special case: Park does not exist
BEGIN
    list_available_campsites(
        p_park_name  => 'Mappe park',
        p_start_date => '2024-03-01',
        p_end_date   => '2024-03-05',
        p_num_people => 4
    );
END;
/
 -- special case: invalid date range 
BEGIN
    list_available_campsites(
        p_park_name  => 'Yellowstone National Park',
        p_start_date => '2024-03-10',
        p_end_date   => '2024-03-05',
        p_num_people => 4
    );
END;
/
-- special case: wrong date
BEGIN
    list_available_campsites(
        p_park_name  => 'Yellowstone National Park',
        p_start_date => '2024/99/99',  
        p_end_date   => '2024-03-05',
        p_num_people => 4
    );
END;
/
