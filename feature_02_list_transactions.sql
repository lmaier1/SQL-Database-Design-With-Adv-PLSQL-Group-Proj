SET SERVEROUTPUT ON;
-- Individual feature 2  (Middley) 
CREATE OR REPLACE PROCEDURE list_transactions_by_visitor (
    p_visitor_name IN Visitor.visitor_name%TYPE
) AS
    v_visitor_id  Visitor.visitor_id%TYPE;
    v_found       BOOLEAN := FALSE;
BEGIN
    -- 1) Check if the visitor exists
    BEGIN
        SELECT visitor_id
        INTO v_visitor_id
        FROM Visitor
        WHERE visitor_name = p_visitor_name;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            DBMS_OUTPUT.PUT_LINE('No such visitor');
            RETURN;
    END;

    -- 2) Print all transactions for that visitor
    FOR rec IN (
        SELECT  t.transaction_id,
                t.transaction_type,
                f.facility_name,
                t.start_time,
                t.number_of_days,
                t.status,
                t.total_price
        FROM Transaction t
        JOIN Facility f
          ON t.facility_id = f.facility_id
        WHERE t.visitor_id = v_visitor_id
        ORDER BY t.start_time
    )
    LOOP
        v_found := TRUE;

        DBMS_OUTPUT.PUT_LINE(
            'Transaction ID: ' || rec.transaction_id ||
            ' | Type: ' || rec.transaction_type ||
            ' | Facility: ' || rec.facility_name ||
            ' | Start Time: ' || TO_CHAR(rec.start_time, 'YYYY-MM-DD HH24:MI:SS') ||
            ' | Days: ' || rec.number_of_days ||
            ' | Status: ' || rec.status ||
            ' | Total Price: ' || rec.total_price
        );
    END LOOP;

    -- Visitor exists but has no transactions
    IF NOT v_found THEN
        DBMS_OUTPUT.PUT_LINE(
            'Visitor "' || p_visitor_name || '" has no transactions.'
        );
    END IF;
END;
/
---Testing Indiviual feature 2(Middley)
Select * from visitor;
Select * from transaction;
-- Regular case: visitor exists and has transactions
EXEC list_transactions_by_visitor('John Smith');
-- Special case 1: visitor exists but has NO transactions
EXEC list_transactions_by_visitor('Ally Stone');
-- Special case 2: visitor does NOT exist
EXEC list_transactions_by_visitor('Erick Stu');
