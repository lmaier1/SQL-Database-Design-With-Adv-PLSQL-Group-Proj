SET SERVEROUTPUT ON;
-- feature 9 (demo)
create or replace procedure cancel_transaction(
    p_transaction_id in number
)
IS

-- variables
    v_visitor_id number;
    v_facility_id number;
    v_start_time timestamp;
    v_transaction_type number;
    v_status number;
    v_number_of_adults number;
    v_number_of_children number;
    v_tour_name varchar2(200);
    v_spots_available number;
    v_new_spots_available number;
    v_count number;
    
BEGIN

-- step 1 checking if transaction exists
    select count(*)
    into v_count
    from Transaction
    where transaction_id = p_transaction_id;
    
    if v_count = 0 then
        dbms_output.put_line('transaction not found');
        return;
    end if;
    
-- getting transaction details
    select visitor_id, facility_id, start_time, transaction_type, 
           status, number_of_adults, number_of_children
    into v_visitor_id, v_facility_id, v_start_time, v_transaction_type,
         v_status, v_number_of_adults, v_number_of_children
    from Transaction
    where transaction_id = p_transaction_id;
    
-- step 2 check if transaction was already canceled
    if v_status = 3 then
        dbms_output.put_line('This transaction already canceled');
        return;
    end if;
    
-- step 3: Update transaction status to canceled
    update Transaction
    set status = 3
    where transaction_id = p_transaction_id;
    
-- step 4: Handle tour reservations (transaction type 3)
    if v_transaction_type = 3 then
    
        -- get tour name and current available spots
        begin
            select t.tour_name, td.spots_available
            into v_tour_name, v_spots_available
            from Tour t
            join Tour_Details td on t.facility_id = td.facility_id
            where t.facility_id = v_facility_id
            and td.tour_start_time = v_start_time;
            
            -- calculate new available spots
            v_new_spots_available := v_spots_available + v_number_of_adults + v_number_of_children;
            
            -- update available spots in Tour_Details
            update Tour_Details
            set spots_available = v_new_spots_available
            where facility_id = v_facility_id
            and tour_start_time = v_start_time;
            
            -- print confirmation message
            dbms_output.put_line('Tour ' || v_tour_name || ' starting at ' || 
                               to_char(v_start_time, 'yyyy-mm-dd hh24:mi:ss') || 
                               ' now has ' || v_new_spots_available || ' available spots');
            
        exception
            when no_data_found then
                dbms_output.put_line('tour details not found for facility ID ' || 
                                   v_facility_id || ' at ' || 
                                   to_char(v_start_time, 'yyyy-mm-dd hh24:mi:ss'));
        end;
    end if;
    
-- step 5: insert message into Message table
    insert into Message (message_id, visitor_id, MessageTime, MessageText)
    values (
        (select coalesce(max(message_id), 0) + 1 from Message),
        v_visitor_id,
        current_timestamp,
        'Your transaction ' || p_transaction_id || ' has been canceled'
    );
    commit;
    
    dbms_output.put_line('Transaction ' || p_transaction_id || ' has been successfully canceled');
end cancel_transaction;
/

-- test 1: cancel a valid transaction
begin
    cancel_transaction(1);
end;
/

-- test 2: try to cancel a non-existent transaction
begin
    cancel_transaction(999);
end;
/

-- test 3: try to cancel an already canceled transaction
begin
    cancel_transaction(1);
end;
/
select * from Transaction;
