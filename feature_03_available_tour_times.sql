SET SERVEROUTPUT ON;
-- Individual feature 3 (Coco)
create or replace procedure AvailableTourTimes(
    p_tour_name in varchar2,
    p_date in date
)

is

    v_tour_exists number;
    v_facility_id number;
    
    cursor tour_t is
        select
            td.tour_start_time,
            td.spots_available
        from Tour_Details td
        join Tour t on td.facility_id = t.facility_id
        where t.tour_name = p_tour_name
        and trunc(td.tour_start_time) = trunc(p_date)
        and td.spots_available > 0
        order by td.tour_start_time;
        
    v_tour_rec tour_t%rowtype;
    v_count number := 0;
    
-- step 1: check if tour exists       
begin
    select count(*)
    into v_tour_exists
    from tour
    where tour_name = p_tour_name;
    
    -- if no tour found, print message
    if v_tour_exists = 0 then
        dbms_output.put_line('no such tour');
        return;
    end if;
    
    select facility_id
    into v_facility_id
    from tour
    where tour_name = p_tour_name
    and rownum = 1;
    
    -- step 2 list tour time and spots
    dbms_output.put_line('tour: ' || p_tour_name);
    dbms_output.put_line('date: ' || to_char(p_date, 'mm/dd/yyyy'));

    open tour_t;
    
    loop
        fetch tour_t into v_tour_rec;
        exit when tour_t%notfound;
        
        v_count := v_count + 1;
        
        dbms_output.put_line('start time: ' || to_char(v_tour_rec.tour_start_time, 'hh24:mi:ss'));
        dbms_output.put_line('available spots: ' || v_tour_rec.spots_available);
    end loop;
    close tour_t;
    
    if v_count = 0 then
        dbms_output.put_line('no available tours on this date');
    else
        dbms_output.put_line('total available sessions: ' || v_count);
    end if;
    
exception
    when no_data_found then
        dbms_output.put_line('no data found for the specified tour');
    when others then
        dbms_output.put_line('error: ' || sqlerrm);
end AvailableTourTimes;
/


--COMPLETELY INDEPENDANT TESTING DATA (not using earlier created tables)
--WHOLE THING CAN BE COPY PASTED IN ONE GO 
SET SERVEROUTPUT ON;

--remove any previously existing tables to avoid issues
BEGIN
    DELETE FROM Tour_Details WHERE facility_id = 990101;
    DELETE FROM Tour          WHERE facility_id = 990101;
    DELETE FROM Facility      WHERE facility_id = 990101;
    DELETE FROM Park          WHERE park_id     = 990001;

    COMMIT;
END;
/

-- Park 
INSERT INTO Park (park_id, park_name, address, state, zipcode)
VALUES (990001, 'Test Adventure Park', '500 Test Lane', 'MD', '21250');

-- Facility
INSERT INTO Facility (
    facility_id, facility_name, park_id,
    facility_type, facility_daily_price,
    child_price, cancellation_fee
) VALUES (
    990101, 'Test Guided Tours', 990001,
    3, 60.00,
    30.00, 15.00
);

-- Tour (uses only this facility_id)
INSERT INTO Tour (facility_id, tour_name, tour_duration)
VALUES (990101, 'Waterfall Hike', 2.5);

-- Tour_Details rows:
-- Two available sessions on 2025-03-10
INSERT INTO Tour_Details (facility_id, tour_start_time, capacity, spots_available)
VALUES (990101, TIMESTAMP '2025-03-10 09:00:00', 20, 5);

INSERT INTO Tour_Details (facility_id, tour_start_time, capacity, spots_available)
VALUES (990101, TIMESTAMP '2025-03-10 13:00:00', 20, 10);

-- One fully booked session on same date (0 spots) – should be ignored
INSERT INTO Tour_Details (facility_id, tour_start_time, capacity, spots_available)
VALUES (990101, TIMESTAMP '2025-03-10 16:00:00', 20, 0);

-- Session on a different date (to show date filter works)
INSERT INTO Tour_Details (facility_id, tour_start_time, capacity, spots_available)
VALUES (990101, TIMESTAMP '2025-03-11 09:00:00', 20, 8);



BEGIN
    DBMS_OUTPUT.PUT_LINE('==============================');
    DBMS_OUTPUT.PUT_LINE('Test 1: Existing tour, date with available sessions');
    DBMS_OUTPUT.PUT_LINE('==============================');
    -- Expect: two sessions (09:00 and 13:00), total sessions = 2
    AvailableTourTimes('Waterfall Hike', DATE '2025-03-10');

    DBMS_OUTPUT.PUT_LINE(CHR(10) || '==============================');
    DBMS_OUTPUT.PUT_LINE('Test 2: Existing tour, date with NO available sessions');
    DBMS_OUTPUT.PUT_LINE('==============================');
    -- No sessions on 2025-03-12 -> "no available tours on this date"
    AvailableTourTimes('Waterfall Hike', DATE '2025-03-12');

    DBMS_OUTPUT.PUT_LINE(CHR(10) || '==============================');
    DBMS_OUTPUT.PUT_LINE('Test 3: Non-existent tour name');
    DBMS_OUTPUT.PUT_LINE('==============================');
    -- No such tour -> "no such tour"
    AvailableTourTimes('Cave Exploration', DATE '2025-03-10');
END;
/
