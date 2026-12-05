SET SERVEROUTPUT ON;
-- feature 10

CREATE OR REPLACE PROCEDURE generate_park_summary (
    p_start_date IN DATE,
    p_end_date   IN DATE
) IS
    -- Variables for Step 1 & 2
    v_total_transactions NUMBER := 0;
    v_total_revenue      NUMBER(10, 2) := 0;
    v_total_visits       NUMBER := 0;

    -- Variables for Step 3 & 4
    v_popular_campsite   VARCHAR2(100);
    v_popular_tour       VARCHAR2(100);

BEGIN
    -- Header for the report
    DBMS_OUTPUT.PUT_LINE('==================================================');
    DBMS_OUTPUT.PUT_LINE('           PARK ACTIVITY SUMMARY REPORT           ');
    DBMS_OUTPUT.PUT_LINE('   Period: ' || TO_CHAR(p_start_date, 'YYYY-MM-DD') || 
                         ' to ' || TO_CHAR(p_end_date, 'YYYY-MM-DD'));
    DBMS_OUTPUT.PUT_LINE('==================================================');

    -- Loop through every park existing in the database
    FOR r_park IN (SELECT park_id, park_name FROM Park ORDER BY park_id) LOOP
        
        DBMS_OUTPUT.PUT_LINE(CHR(10) || 'Park: ' || r_park.park_name);
        DBMS_OUTPUT.PUT_LINE('----------------------------------------');

       
        -- Step 1: Total Uncanceled Transactions & Total Revenue
        
        SELECT COUNT(*), NVL(SUM(total_price), 0)
        INTO v_total_transactions, v_total_revenue
        FROM Transaction t
        JOIN Facility f ON t.facility_id = f.facility_id
        WHERE f.park_id = r_park.park_id
          AND t.status != 3 -- Exclude canceled (Status 3)
          AND t.start_time BETWEEN p_start_date AND p_end_date;

        DBMS_OUTPUT.PUT_LINE(' > Total Transactions: ' || v_total_transactions);
        DBMS_OUTPUT.PUT_LINE(' > Total Revenue:      $' || TO_CHAR(v_total_revenue, 'FM999,999,990.00'));

  
        -- Step 2: Total Visits (Transaction Type = 1)
        
        SELECT COUNT(*)
        INTO v_total_visits
        FROM Transaction t
        JOIN Facility f ON t.facility_id = f.facility_id
        WHERE f.park_id = r_park.park_id
          AND t.transaction_type = 1 -- Visits/Entrance
          AND t.status != 3
          AND t.start_time BETWEEN p_start_date AND p_end_date;

        DBMS_OUTPUT.PUT_LINE(' > Total Visits:       ' || v_total_visits);

  
        -- Step 3: Most Popular Campsite (Transaction Type = 2)
      
        BEGIN
            v_popular_campsite := NULL; -- Reset
            
            SELECT facility_name
            INTO v_popular_campsite
            FROM (
                SELECT f.facility_name, COUNT(*) as reservation_count
                FROM Transaction t
                JOIN Facility f ON t.facility_id = f.facility_id
                WHERE f.park_id = r_park.park_id
                  AND t.transaction_type = 2 -- Campsites
                  AND t.status != 3
                  AND t.start_time BETWEEN p_start_date AND p_end_date
                GROUP BY f.facility_name
                ORDER BY reservation_count DESC
            )
            WHERE ROWNUM = 1;

            DBMS_OUTPUT.PUT_LINE(' > Most Popular Camp:  ' || v_popular_campsite);
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                DBMS_OUTPUT.PUT_LINE(' > Most Popular Camp:  (No reservations found)');
        END;


        -- Step 4: Most Popular Tour (Transaction Type = 3)
      
        BEGIN
            v_popular_tour := NULL; -- Reset

            SELECT facility_name
            INTO v_popular_tour
            FROM (
                SELECT f.facility_name, COUNT(*) as reservation_count
                FROM Transaction t
                JOIN Facility f ON t.facility_id = f.facility_id
                WHERE f.park_id = r_park.park_id
                  AND t.transaction_type = 3 -- Tours
                  AND t.status != 3
                  AND t.start_time BETWEEN p_start_date AND p_end_date
                GROUP BY f.facility_name
                ORDER BY reservation_count DESC
            )
            WHERE ROWNUM = 1;

            DBMS_OUTPUT.PUT_LINE(' > Most Popular Tour:  ' || v_popular_tour);
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                DBMS_OUTPUT.PUT_LINE(' > Most Popular Tour:  (No reservations found)');
        END;

    END LOOP;
    
    DBMS_OUTPUT.PUT_LINE(CHR(10) || '==================================================');
    DBMS_OUTPUT.PUT_LINE('End of Report');
END;
/

-- test case
SET SERVEROUTPUT ON;

BEGIN
    -- Example: Running the report for the year 2024
    -- Adjust the dates below if you want to capture different transactions
    generate_park_summary(
        p_start_date => TO_DATE('2024-01-01', 'YYYY-MM-DD'),
        p_end_date   => TO_DATE('2024-12-31', 'YYYY-MM-DD')
    );
END;
/
