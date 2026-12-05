-- create park table (creation verified)
CREATE TABLE Park(
    park_id      NUMBER(6)      PRIMARY KEY,
    park_name    VARCHAR2(100)  NOT NULL,
    address      VARCHAR2(150),
    state        VARCHAR2(50),
    zipcode      VARCHAR2(10)
);


-- create visitor table (creation verified)
CREATE TABLE Visitor(
    visitor_id     NUMBER(6)       PRIMARY KEY,
    visitor_name   VARCHAR2(100)   NOT NULL,
    visitor_email  VARCHAR2(100)   UNIQUE NOT NULL,
    address        VARCHAR2(150),
    state          VARCHAR2(50),
    zipcode        VARCHAR2(10)
);


-- create facility table (creation verified)
CREATE TABLE Facility(
    facility_id         NUMBER(6)       PRIMARY KEY,
    facility_name       VARCHAR2(100)   NOT NULL,
    park_id             NUMBER(6)       NOT NULL,
    facility_type       NUMBER(1)       CHECK (facility_type IN (1, 2, 3, 4)),
    facility_daily_price NUMBER(8,2)    NOT NULL,
    child_price         NUMBER(8,2),
    cancellation_fee    NUMBER(8,2),
    CONSTRAINT fk_facility_park
        FOREIGN KEY (park_id) REFERENCES Park(park_id)
);
-- create campsite table (creation verified)
CREATE TABLE Campsite(
    facility_id     NUMBER(6)    PRIMARY KEY,
    max_people      NUMBER(4)    CHECK (max_people > 0),
    CONSTRAINT fk_campsite_facility
        FOREIGN KEY (facility_id) REFERENCES Facility(facility_id)
);

-- create parking_lot table (creation verified)
CREATE TABLE Parking_Lot(
    facility_id     NUMBER(6)   PRIMARY KEY,
    capacity        NUMBER(5)   CHECK (capacity > 0),
    spots_taken     NUMBER(5)   DEFAULT 0 CHECK (spots_taken >= 0),
    status          NUMBER(1)   CHECK (status IN (1, 2, 3, 4)),
    CONSTRAINT fk_parking_facility
        FOREIGN KEY (facility_id) REFERENCES Facility(facility_id)
);

-- create tour table (creation verified)
CREATE TABLE Tour(
    facility_id     NUMBER(6)    PRIMARY KEY,
    tour_name		VARCHAR (200),
    tour_duration   NUMBER(4,1)  CHECK (tour_duration > 0),
    CONSTRAINT fk_tour_facility
        FOREIGN KEY (facility_id) REFERENCES Facility(facility_id)
);

-- create tour details table (creation verified)
CREATE TABLE Tour_Details(
    facility_id        NUMBER(6),
    tour_start_time    TIMESTAMP      NOT NULL,
    capacity           NUMBER(5)      CHECK (capacity > 0),
    spots_available    NUMBER(5)      CHECK (spots_available >= 0),
    
    CONSTRAINT pk_tour_details
        PRIMARY KEY (facility_id, tour_start_time),
    
    CONSTRAINT fk_tour_details_facility
        FOREIGN KEY (facility_id)
        REFERENCES Tour(facility_id)
);


-- create transaction table (creation verified)
CREATE TABLE Transaction(
    transaction_id     NUMBER(10)      PRIMARY KEY,
    visitor_id         NUMBER(10)      NOT NULL,
    transaction_type   NUMBER(1)       CHECK (transaction_type BETWEEN 1 AND 4),
    facility_id        NUMBER(10)      NOT NULL,
    start_time         TIMESTAMP       DEFAULT CURRENT_TIMESTAMP,
    number_of_days     NUMBER(3)       CHECK (number_of_days >= 0),
    number_of_adults   NUMBER(3)       CHECK (number_of_adults >= 0),
    number_of_children NUMBER(3)       CHECK (number_of_children >= 0),
    total_price        NUMBER(10,2)    CHECK (total_price >= 0),
    status             NUMBER(1)       CHECK (status BETWEEN 1 AND 3),
    
    CONSTRAINT fk_visitor
        FOREIGN KEY (visitor_id)
        REFERENCES Visitor(visitor_id),

    CONSTRAINT fk_facility
        FOREIGN KEY (facility_id)
        REFERENCES Facility(facility_id)
);

-- create message table (message verified)
CREATE TABLE Message (
    message_id INT PRIMARY KEY,
    visitor_id INT,
    MessageTime TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    MessageText VARCHAR(500),
    FOREIGN KEY (visitor_id) REFERENCES Visitor(visitor_id)
);
