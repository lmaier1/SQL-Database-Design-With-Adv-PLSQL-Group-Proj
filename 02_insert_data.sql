-- insert into park table
insert into Park values (1, 'Yellowstone National Park', 'PO Box 168, Yellowstone National Park', 'Wyoming', '82190');
insert into Park values (2, 'Grand Canyon National Park', '20 South Entrance Rd', 'Arizona', '86023');
insert into Park values (3, 'Rocky Mountain National Park', '1000 US Hwy 36', 'Colorado', '80517');

-- insert into visitor table
insert into Visitor values (1, 'John Smith', 'john.smith@email.com', '123 Main St', 'California', '90210');
insert into Visitor values (2, 'Mike Davis', 'mike.davis@email.com', '789 Pine Rd', 'Texas', '75001');
insert into Visitor values (3, 'David Brown', 'david.brown@email.com', '654 Maple Dr', 'Washington', '98101');
insert into Visitor values (4, 'Ally Stone', 'ally.stone@email.com', '401 River Dr', 'Maryland', '21250');


-- insert into facility table (inserts verified)
insert into Facility values (1, 'Yellowstone National Park', 1, 1, 35.00, 10.00, 15.00);
insert into Facility values (2, 'Grand Canyon National Park', 2, 3, 35.00, 10.00, 15.00);
insert into Facility values (3, 'Rocky Mountain National Park', 3, 4, 35.00, 10.00, 15.00);
insert into Facility values (11, 'Yellowstone – Canyon Camp A', 1, 2, 45.00, NULL, 10.00);
insert into Facility values (12, 'Yellowstone – River Camp B', 1, 2, 50.00, NULL, 12.00);
insert into Facility values (21, 'Grand Canyon – South Rim Camp', 2, 2, 40.00, NULL, 8.00);
insert into Facility values (22, 'Grand Canyon – North Rim Camp', 2, 2, 42.00, NULL, 9.00);
insert into Facility values (31, 'Rocky – Bear Lake Camp', 3, 2, 38.00, NULL, 7.00);



-- insert into campsite table (inserts verified)
insert into Campsite values (11, 4);  
insert into Campsite values (12, 8);  
insert into Campsite values (21, 4);  
insert into Campsite values (22, 6);   
insert into Campsite values (31, 10); 

-- insert into parking_lot table (inserts verified)
insert into Parking_Lot values (1, 500, 350, 1);
insert into Parking_Lot values (2, 300, 350, 2);
insert into Parking_Lot values (3, 400, 350, 3);

-- insert into tour table (inserts verified)
insert into Tour values (1, 'Yellowstone National Park',2.5);
insert into Tour values (2,'Grand Canyon National Park', 1.5);
insert into Tour values (3, 'Rocky Mountain National Park',3.5);


--insert into tour details (inserts verified)
INSERT INTO Tour_Details (facility_id, tour_start_time, capacity, spots_available)
VALUES (1, TO_TIMESTAMP('2025-11-01 09:00:00', 'YYYY-MM-DD HH24:MI:SS'), 30, 30);

INSERT INTO Tour_Details (facility_id, tour_start_time, capacity, spots_available)
VALUES (2, TO_TIMESTAMP('2025-11-01 14:00:00', 'YYYY-MM-DD HH24:MI:SS'), 30, 25);

INSERT INTO Tour_Details (facility_id, tour_start_time, capacity, spots_available)
VALUES (3, TO_TIMESTAMP('2025-11-02 10:00:00', 'YYYY-MM-DD HH24:MI:SS'), 20, 15);


-- insert into transaction table (inserts verified)
insert into Transaction values (1, 1, 1, 1, timestamp '2024-01-15 10:30:00', 3, 2, 1, 150.00, 1);
insert into Transaction values (2, 2, 2, 2, timestamp '2024-01-16 09:15:00', 1, 1, 0, 25.00, 1);
insert into Transaction values (3, 3, 3, 3, timestamp '2024-01-17 14:00:00', 0, 2, 2, 60.00, 2);
insert into Transaction values (4, 1, 2, 11, timestamp '2024-03-02 10:00:00',3,            
    2, 0, 135.00, 1);
insert into Transaction values (5, 2, 2, 31, timestamp '2024-05-01 15:00:00', 5, 2,1, 200.00, 1);

insert into Transaction values (6, 3, 2, 21, timestamp '2024-04-10 09:00:00', 2, 2, 0, 80.00, 3);


-- insert into message table (inserts verified)
insert into Message values (1, 1, timestamp '2024-01-15 11:20:00', 'thank you for your service!');
insert into Message values (2, 2, timestamp '2024-01-16 10:45:00', 'thank you for your service!');
insert into Message values (3, 3, timestamp '2024-01-17 15:30:00', 'thank you for your service!');

COMMIT;
