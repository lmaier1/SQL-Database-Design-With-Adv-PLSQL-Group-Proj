SET SERVEROUTPUT ON;
--feature 7
CREATE OR REPLACE PROCEDURE reserve_tour_v1 (
    p_facility_id        IN NUMBER,
    p_visitor_id         IN NUMBER,
    p_start_time         IN TIMESTAMP,
    p_number_of_adults   IN NUMBER,
    p_number_of_children IN NUMBER
) IS
    v_count            NUMBER;
    v_spots_available  NUMBER;
    v_needed           NUMBER;

    v_daily_price      NUMBER(8,2);
    v_child_price      NUMBER(8,2);
    v_total_price      NUMBER(10,2);

    v_new_tid          NUMBER(10);

    v_new_mid          NUMBER;
    v_facility_name    VARCHAR2(100);
    v_message_text     VARCHAR2(500);
BEGIN
    v_needed := p_number_of_adults + p_number_of_children;

    --tour exists
    SELECT COUNT(*)
    INTO v_count
    FROM Tour
    WHERE facility_id = p_facility_id;

    IF v_count = 0 THEN
        DBMS_OUTPUT.PUT_LINE('No such tour');
        RETURN;
    END IF;

    --visitor exists
    SELECT COUNT(*)
    INTO v_count
    FROM Visitor
    WHERE visitor_id = p_visitor_id;

    IF v_count = 0 THEN
        DBMS_OUTPUT.PUT_LINE('No such visitor');
        RETURN;
    END IF;
--check for conflicting reservation (reservation exists)
SELECT COUNT(*)
INTO v_count
FROM Transaction
WHERE transaction_type = 3       
  AND status = 1                 
  AND facility_id = p_facility_id
  AND start_time = p_start_time;

IF v_count > 0 THEN
    DBMS_OUTPUT.PUT_LINE('The campsite is not available due to a conflict');
    RETURN;
END IF;



    --correct time
    SELECT COUNT(*)
    INTO v_count
    FROM Tour_Details
    WHERE facility_id = p_facility_id
      AND tour_start_time = p_start_time;

    IF v_count = 0 THEN
        DBMS_OUTPUT.PUT_LINE('No tour at the given time');
        RETURN;
    END IF;

    -- get available spots
    SELECT spots_available
    INTO v_spots_available
    FROM Tour_Details
    WHERE facility_id = p_facility_id
      AND tour_start_time = p_start_time;

    -- check capacity
    IF v_spots_available < v_needed THEN
        DBMS_OUTPUT.PUT_LINE('Insufficient capacity');
        RETURN;
    END IF;

    --calculate price
    SELECT facility_daily_price,
           child_price,
           facility_name
    INTO v_daily_price, v_child_price, v_facility_name
    FROM Facility
    WHERE facility_id = p_facility_id;

    IF v_child_price IS NULL THEN
        v_child_price := 0;
    END IF;

    v_total_price := (v_daily_price * p_number_of_adults)
                   + (v_child_price * p_number_of_children);

    -- gte new transaction ID for insert
    SELECT COUNT(*)
    INTO v_count
    FROM Transaction;

    IF v_count = 0 THEN
        v_new_tid := 1;
    ELSE
        SELECT MAX(transaction_id) + 1
        INTO v_new_tid
        FROM Transaction;
    END IF;

    --insert transaction
    INSERT INTO Transaction (
        transaction_id, visitor_id, transaction_type, facility_id,
        start_time, number_of_days, number_of_adults, number_of_children,
        total_price, status
    ) VALUES (
        v_new_tid, p_visitor_id, 3, p_facility_id,
        p_start_time, 1, p_number_of_adults, p_number_of_children,
        v_total_price, 1
    );

    -- reduce available spots
    UPDATE Tour_Details
    SET spots_available = spots_available - v_needed
    WHERE facility_id = p_facility_id
      AND tour_start_time = p_start_time;

    -- get new message ID for insert
    SELECT COUNT(*)
    INTO v_count
    FROM Message;

    IF v_count = 0 THEN
        v_new_mid := 1;
    ELSE
        SELECT MAX(message_id) + 1
        INTO v_new_mid
        FROM Message;
    END IF;

    -- insert message
    v_message_text :=
        'Thanks for reserving campsite ' || v_facility_name ||
        ' from ' || TO_CHAR(p_start_time, 'YYYY-MM-DD HH24:MI:SS') ||
        ' for ' || 1 || ' days';

    INSERT INTO Message (message_id, visitor_id, messageTime, messageText)
    VALUES (v_new_mid, p_visitor_id, SYSTIMESTAMP, v_message_text);

    DBMS_OUTPUT.PUT_LINE('Tour reserved successfully. Transaction ID = ' || v_new_tid);
    DBMS_OUTPUT.PUT_LINE('Total price = ' || TO_CHAR(v_total_price, 'FM9999990.00'));
END;
/

--deletion and inserts necessary
DELETE FROM Transaction  WHERE facility_id IN (910300);
DELETE FROM Tour_Details WHERE facility_id IN (910300);
DELETE FROM Tour         WHERE facility_id IN (910300);
DELETE FROM Campsite     WHERE facility_id IN (910300);
DELETE FROM Parking_Lot  WHERE facility_id IN (910300);
DELETE FROM Facility     WHERE facility_id IN (910300);
DELETE FROM Visitor      WHERE visitor_id IN (910200);
DELETE FROM Park         WHERE park_id     IN (910100);

--view existing transaction and messages
SELECT * FROM transaction;
SELECT * FROM message;

-- Park
INSERT INTO Park (park_id, park_name, address, state, zipcode)
VALUES (910100, 'Test Park 910100', '1 Test Rd', 'MD', '21000');

-- Visitor
INSERT INTO Visitor (visitor_id, visitor_name, visitor_email, address, state, zipcode)
VALUES (910200, 'Test Visitor 910200', 'visitor910200@test.com', '2 Visitor Ln', 'MD', '21001');

-- Facility (tour facility)
INSERT INTO Facility (facility_id, facility_name, park_id, facility_type, facility_daily_price, child_price, cancellation_fee)
VALUES (910300, 'Test Tour Facility 910300', 910100, 3, 50.00, 25.00, 10.00);

-- Tour
INSERT INTO Tour (facility_id, tour_name, tour_duration)
VALUES (910300, 'Test Tour 910300', 2.0);

-- Tour_Details (one session)
INSERT INTO Tour_Details (facility_id, tour_start_time, capacity, spots_available)
VALUES (910300, TIMESTAMP '2026-01-15 10:00:00', 10, 10);


--we need to open transaction and message tables to view the updated
SELECT * FROM message;
SELECT * FROM transaction;


--no such tour
BEGIN
  reserve_tour_v1(
    p_facility_id => 999999,
    p_visitor_id  => 910200,
    p_start_time  => TIMESTAMP '2026-01-15 10:00:00',
    p_number_of_adults => 1,
    p_number_of_children => 0
  );
END;
/
--no such visitor
BEGIN
  reserve_tour_v1(
    p_facility_id => 910300,
    p_visitor_id  => 999999,
    p_start_time  => TIMESTAMP '2026-01-15 10:00:00',
    p_number_of_adults => 1,
    p_number_of_children => 0
  );
END;
/

--incorrect time
BEGIN
  reserve_tour_v1(
    p_facility_id => 910300,
    p_visitor_id  => 910200,
    p_start_time  => TIMESTAMP '2026-01-15 12:00:00',
    p_number_of_adults => 1,
    p_number_of_children => 0
  );
END;
/

--no capacity
BEGIN
  reserve_tour_v1(
    p_facility_id => 910300,
    p_visitor_id  => 910200,
    p_start_time  => TIMESTAMP '2026-01-15 10:00:00',
    p_number_of_adults => 9,
    p_number_of_children => 5   
  );
END;
/

--normal case reservation made
BEGIN
  reserve_tour_v1(
    p_facility_id => 910300,
    p_visitor_id  => 910200,
    p_start_time  => TIMESTAMP '2026-01-15 10:00:00',
    p_number_of_adults => 2,
    p_number_of_children => 3   -- total 5 <= 10
  );
END;
/

--showing that updates where made 
SELECT * FROM transaction WHERE facility_id = 910300;
SELECT * FROM Message WHERE message_id = (SELECT MAX(message_id) FROM Message);
