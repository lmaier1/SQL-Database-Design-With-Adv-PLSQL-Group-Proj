SET SERVEROUTPUT ON;
-- featute 8
CREATE OR REPLACE PROCEDURE reserve_tour_v2 (
    p_facility_id        IN NUMBER,
    p_visitor_id         IN NUMBER,
    p_start_time         IN TIMESTAMP,
    p_num_adults         IN NUMBER,
    p_num_children       IN NUMBER
) AS
    v_count              NUMBER;
    v_spots_available    NUMBER;
    v_daily_price        Facility.facility_daily_price%TYPE;
    v_child_price        Facility.child_price%TYPE;
    v_total_price        NUMBER(10,2);
    v_transaction_id     NUMBER;
    v_facility_name      Facility.facility_name%TYPE;
BEGIN
    -- 1. Check if tour exists
    SELECT COUNT(*)
    INTO v_count
    FROM Tour
    WHERE facility_id = p_facility_id;

    IF v_count = 0 THEN
        DBMS_OUTPUT.PUT_LINE('No such tour');
        RETURN;
    END IF;

    -- 2. Check if visitor exists
    SELECT COUNT(*)
    INTO v_count
    FROM Visitor
    WHERE visitor_id = p_visitor_id;

    IF v_count = 0 THEN
        DBMS_OUTPUT.PUT_LINE('No such visitor');
        RETURN;
    END IF;

    -- 3. Check if tour exists at given time
    SELECT COUNT(*)
    INTO v_count
    FROM Tour_Details
    WHERE facility_id = p_facility_id
      AND tour_start_time = p_start_time;

    IF v_count = 0 THEN
        DBMS_OUTPUT.PUT_LINE('No tour at the given time');
        RETURN;
    END IF;

    -- 4. Check capacity 
    SELECT spots_available
    INTO v_spots_available
    FROM Tour_Details
    WHERE facility_id = p_facility_id
      AND tour_start_time = p_start_time
      FOR UPDATE;

    IF v_spots_available < (p_num_adults + p_num_children) THEN
        DBMS_OUTPUT.PUT_LINE('Insufficient capacity');
        RETURN;
    END IF;

    -- 5. Compute total price
    SELECT facility_daily_price, NVL(child_price, 0), facility_name
    INTO v_daily_price, v_child_price, v_facility_name
    FROM Facility
    WHERE facility_id = p_facility_id;

    v_total_price :=
        (v_daily_price * p_num_adults) +
        (v_child_price * p_num_children);

    -- 6. Insert transaction 
    SELECT NVL(MAX(transaction_id), 0) + 1
    INTO v_transaction_id
    FROM Transaction;

    INSERT INTO Transaction (
        transaction_id,
        visitor_id,
        transaction_type,
        facility_id,
        start_time,
        number_of_days,
        number_of_adults,
        number_of_children,
        total_price,
        status
    ) VALUES (
        v_transaction_id,
        p_visitor_id,
        3,
        p_facility_id,
        p_start_time,
        1,
        p_num_adults,
        p_num_children,
        v_total_price,
        1
    );

    -- Update available spots
    UPDATE Tour_Details
    SET spots_available = spots_available - (p_num_adults + p_num_children)
    WHERE facility_id = p_facility_id
      AND tour_start_time = p_start_time;

    -- 7. Insert message
    INSERT INTO Message (
        message_id,
        visitor_id,
        MessageTime,
        MessageText
    ) VALUES (
        (SELECT NVL(MAX(message_id),0) + 1 FROM Message),
        p_visitor_id,
        CURRENT_TIMESTAMP,
        'Thanks for reserving tour ' || v_facility_name ||
        ' started at ' || TO_CHAR(p_start_time, 'YYYY-MM-DD HH24:MI')
    );

    COMMIT;

    DBMS_OUTPUT.PUT_LINE('Tour reserved successfully');

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
END;
/

-- calling RESERVE TOUR with expected output "no such tour"
BEGIN
    reserve_tour_v2(
        p_facility_id  => 999,
        p_visitor_id   => 1,
        p_start_time   => TIMESTAMP '2025-11-01 09:00:00',
        p_num_adults   => 1,
        p_num_children => 0
    );
END;
/

-- calling reserve tour with expected output "no such visitor"
BEGIN
    reserve_tour_v2(
        p_facility_id  => 1,
        p_visitor_id   => 999,
        p_start_time   => TIMESTAMP '2025-11-01 09:00:00',
        p_num_adults   => 1,
        p_num_children => 0
    );
END;
/

-- calling reserve tour with expected output "no tour at the given time"
BEGIN
    reserve_tour_v2(
        p_facility_id  => 1,
        p_visitor_id   => 1,
        p_start_time   => TIMESTAMP '2025-12-01 09:00:00',
        p_num_adults   => 1,
        p_num_children => 0
    );
END;
/

-- successful registration
BEGIN
    reserve_tour_v2(
        p_facility_id  => 1,
        p_visitor_id   => 1,
        p_start_time   => TIMESTAMP '2025-11-01 09:00:00',
        p_num_adults   => 2,
        p_num_children => 1
    );
END;
/
-- insufficient capacity
BEGIN
    reserve_tour_v2(
        p_facility_id  => 1,
        p_visitor_id   => 1,
        p_start_time   => TIMESTAMP '2025-11-01 09:00:00',
        p_num_adults   => 200000,
        p_num_children => 1
    );
END;
/





select * from Transaction;
