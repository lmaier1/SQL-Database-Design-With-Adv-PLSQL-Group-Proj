SET SERVEROUTPUT ON;
-- Individual feature 1 [Angelo]
CREATE SEQUENCE visitor_seq
START WITH 5 -- since we already have visitors with IDs 1–4
INCREMENT BY 1;

CREATE OR REPLACE PROCEDURE add_visitor (
    p_name     IN Visitor.visitor_name%TYPE,
    p_email    IN Visitor.visitor_email%TYPE,
    p_address  IN Visitor.address%TYPE,
    p_state    IN Visitor.state%TYPE,
    p_zipcode  IN Visitor.zipcode%TYPE
) AS
    v_visitor_id Visitor.visitor_id%TYPE;
BEGIN
    -- Check if visitor with same email exists
    SELECT visitor_id INTO v_visitor_id
    FROM Visitor
    WHERE visitor_email = p_email;

    -- If found, update address, state, and zipcode
    UPDATE Visitor
    SET address = p_address,
        state = p_state,
        zipcode = p_zipcode
    WHERE visitor_id = v_visitor_id;

    DBMS_OUTPUT.PUT_LINE('The visitor already exists. Info updated.');

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        -- If not found, insert new visitor
        v_visitor_id := visitor_seq.NEXTVAL;

        INSERT INTO Visitor (
            visitor_id, visitor_name, visitor_email,
            address, state, zipcode
        ) VALUES (
            v_visitor_id, p_name, p_email,
            p_address, p_state, p_zipcode
        );

        DBMS_OUTPUT.PUT_LINE('New visitor added. Visitor ID: ' || v_visitor_id);
END;
/
BEGIN
    add_visitor(
        p_name    => 'Satoru Gojo',
        p_email   => 'TheStrongest@gmail.com',
        p_address => '456 Hollow Purple',
        p_state   => 'Maryland',
        p_zipcode => '21060'
    );
END;
/
--duplicate visitor
BEGIN
    add_visitor(
        p_name    => 'Satoru Gojo',
        p_email   => 'TheStrongest@gmail.com',
        p_address => '456 Hollow Purple',
        p_state   => 'Maryland',
        p_zipcode => '21060'
    );
END;
/
