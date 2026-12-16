
CREATE DATABASE IF NOT EXISTS foodshare_phase3;
USE foodshare_phase3;


CREATE TABLE Restaurant (
    Restaurant_ID INT PRIMARY KEY,
    Restaurant_Name VARCHAR(100) NOT NULL,
    Phone VARCHAR(20) NOT NULL,
    Email VARCHAR(120) NOT NULL UNIQUE
);


CREATE TABLE Location (
    Location_ID INT PRIMARY KEY,
    Restaurant_ID INT NOT NULL UNIQUE,
    Address VARCHAR(200) NOT NULL,
    City VARCHAR(60) NOT NULL,
    Pincode VARCHAR(10) NOT NULL,
    Latitude DECIMAL(9,6),  
    
    Longitude DECIMAL(9,6),
    FOREIGN KEY (Restaurant_ID)
        REFERENCES Restaurant(Restaurant_ID),
    CHECK (Latitude BETWEEN -90 AND 90),
    CHECK (Longitude BETWEEN -180 AND 180)
);


CREATE TABLE Food_Category (
    Category_ID INT PRIMARY KEY,
    Category_Name VARCHAR(80) NOT NULL UNIQUE,
    Description VARCHAR(255)
);


CREATE TABLE Food_Type (
    FoodType_ID INT PRIMARY KEY,
    Category_ID INT NOT NULL,
    FoodType_Name VARCHAR(80) NOT NULL,
    Description VARCHAR(255),
    FOREIGN KEY (Category_ID)
        REFERENCES Food_Category(Category_ID)
);


CREATE TABLE Food_Donation (
    Donation_ID INT PRIMARY KEY,
    Restaurant_ID INT NOT NULL,
    Donation_Date DATE NOT NULL,
    Available_Meals INT NOT NULL,
    Description VARCHAR(255),
    Status VARCHAR(20) NOT NULL DEFAULT 'Available',
    FOREIGN KEY (Restaurant_ID)
        REFERENCES Restaurant(Restaurant_ID),
    CHECK (Available_Meals > 0),
    CHECK (Status IN (
        'Available', 'Requested', 'Picked Up',
        'Delivered', 'Cancelled'
    ))
);


CREATE TABLE Donation_Item (
    DonationItem_ID INT PRIMARY KEY,
    Donation_ID INT NOT NULL,
    FoodType_ID INT NOT NULL,
    Quantity DECIMAL(10,2) NOT NULL,
    Unit VARCHAR(30) NOT NULL,
    FOREIGN KEY (Donation_ID)
        REFERENCES Food_Donation(Donation_ID)
        ON DELETE CASCADE,
    FOREIGN KEY (FoodType_ID)
        REFERENCES Food_Type(FoodType_ID),
    CHECK (Quantity > 0)
);


CREATE TABLE Recipient (
    Recipient_ID INT PRIMARY KEY,
    Recipient_Name VARCHAR(100) NOT NULL,
    Phone VARCHAR(20) NOT NULL,
    Email VARCHAR(120) UNIQUE,
    Address VARCHAR(200) NOT NULL,
    City VARCHAR(60) NOT NULL,
    Recipient_Type VARCHAR(20) NOT NULL,
    CHECK (Recipient_Type IN (
        'Individual', 'Organization'
    ))
);

CREATE TABLE Volunteer (
    Volunteer_ID INT PRIMARY KEY,
    Volunteer_Name VARCHAR(100) NOT NULL,
    Phone VARCHAR(20) NOT NULL,
    Email VARCHAR(120) UNIQUE,
    Availability VARCHAR(60),
    City VARCHAR(60) NOT NULL
);


CREATE TABLE Pickup_Request (
    Request_ID INT PRIMARY KEY,
    Recipient_ID INT NOT NULL,
    Donation_ID INT NOT NULL,
    Request_Date DATE NOT NULL,
    Requested_Meals INT NOT NULL,
    Request_Status VARCHAR(20) NOT NULL
        DEFAULT 'Pending',
    FOREIGN KEY (Recipient_ID)
        REFERENCES Recipient(Recipient_ID),
    FOREIGN KEY (Donation_ID)
        REFERENCES Food_Donation(Donation_ID),
    CHECK (Requested_Meals > 0),
    CHECK (Request_Status IN (
        'Pending', 'Approved', 'Rejected',
        'Completed', 'Cancelled'
    ))
);


CREATE TABLE Pickup (
    Pickup_ID INT PRIMARY KEY,
    Donation_ID INT NOT NULL UNIQUE,
    Volunteer_ID INT NOT NULL,
    Recipient_ID INT NOT NULL,
    Pickup_Date DATE NOT NULL,
    Pickup_Time TIME,
    Delivery_Time TIME,
    Pickup_Status VARCHAR(20) NOT NULL
        DEFAULT 'Scheduled',
    FOREIGN KEY (Donation_ID)
        REFERENCES Food_Donation(Donation_ID),
    FOREIGN KEY (Volunteer_ID)
        REFERENCES Volunteer(Volunteer_ID),
    FOREIGN KEY (Recipient_ID)
        REFERENCES Recipient(Recipient_ID),
    CHECK (Pickup_Status IN (
        'Scheduled', 'Collected',
        'Delivered', 'Cancelled'
    )),
    CHECK (
        Delivery_Time IS NULL
        OR Pickup_Time IS NULL
        OR Delivery_Time >= Pickup_Time
    )
);


USE foodshare_phase3;

INSERT INTO Restaurant VALUES
(1, 'Green Bowl', '9876500001', 'green@example.com'),
(2, 'Food Palace', '9876500002', 'palace@example.com'),
(3, 'Fresh Bites', '9876500003', 'fresh@example.com');

INSERT INTO Location VALUES
(101, 1, 'Sector 17', 'Chandigarh', '160017', 30.7415, 76.7821),
(102, 2, 'Model Town', 'Patiala', '147001', 30.3398, 76.3869),
(103, 3, 'Main Market', 'Rajpura', '140401', 30.4780, 76.5920);

INSERT INTO Food_Category VALUES
(1, 'Cooked Food', 'Freshly prepared meals'),
(2, 'Bakery', 'Baked food products'),
(3, 'Fruits', 'Fresh fruits');

INSERT INTO Food_Type VALUES
(101, 1, 'Rice', 'Cooked rice'),
(102, 1, 'Dal', 'Cooked lentils'),
(103, 2, 'Bread', 'Bakery bread'),
(104, 3, 'Apple', 'Fresh apples');

INSERT INTO Food_Donation VALUES
(201, 1, '2026-11-11', 50, 'Fresh lunch meals', 'Available'),
(202, 2, '2026-11-11', 30, 'Evening food', 'Requested'),
(203, 3, '2026-11-11', 40, 'Surplus food', 'Delivered');

INSERT INTO Donation_Item VALUES
(301, 201, 101, 20, 'Plates'),
(302, 201, 102, 30, 'Bowls'),
(303, 202, 103, 15, 'Packets'),
(304, 203, 104, 40, 'Pieces');

INSERT INTO Recipient VALUES
(401, 'Helping Hands NGO', '9876511111',
 'help@example.com', 'Sector 22',
 'Chandigarh', 'Organization'),
(402, 'Aman Sharma', '9876511112',
 'aman@example.com', 'Model Town',
 'Patiala', 'Individual'),
(403, 'Care Foundation', '9876511113',
 'care@example.com', 'Main Road',
 'Rajpura', 'Organization');

INSERT INTO Volunteer VALUES
(501, 'Rahul', '9876522221',
 'rahul@example.com', 'Morning', 'Chandigarh'),
(502, 'Simran', '9876522222',
 'simran@example.com', 'Evening', 'Patiala'),
(503, 'Karan', '9876522223',
 'karan@example.com', 'Full Day', 'Rajpura');

INSERT INTO Pickup_Request VALUES
(601, 401, 201, '2026-11-11', 20, 'Pending'),
(602, 402, 202, '2026-11-11', 15, 'Approved'),
(603, 403, 203, '2026-11-11', 30, 'Completed');

INSERT INTO Pickup VALUES
(701, 202, 502, 402, '2026-11-11',
 '17:00:00', NULL, 'Scheduled'),
(702, 203, 503, 403, '2026-11-11',
 '12:00:00', '13:00:00', 'Delivered');


USE foodshare_phase3;
SHOW TABLES;


USE foodshare_phase3;
DESCRIBE Pickup;


SELECT * FROM Restaurant;


SELECT r.Restaurant_ID,r.Restaurant_Name,d.Donation_ID,d.Donation_Date,d.Available_Meals,d.Status
FROM Restaurant r
JOIN Food_Donation d
ON r.Restaurant_ID = d.Restaurant_ID;


SELECT d.DonationItem_ID, f.FoodType_Name, c.Category_Name, d.Quantity,d.Unit
FROM Donation_Item d
JOIN Food_Type f
    ON d.FoodType_ID = f.FoodType_ID
JOIN Food_Category c
    ON f.Category_ID = c.Category_ID;



SELECT r.Recipient_Name, p.Request_ID, p.Donation_ID, p.Requested_Meals, p.Request_Status
FROM Recipient r
JOIN Pickup_Request p
ON r.Recipient_ID = p.Recipient_ID;


SELECT p.Pickup_ID, v.Volunteer_Name, r.Recipient_Name, p.Pickup_Date, p.Pickup_Status
FROM Pickup p
JOIN Volunteer v
ON p.Volunteer_ID = v.Volunteer_ID
JOIN Recipient r
ON p.Recipient_ID = r.Recipient_ID;


INSERT INTO Donation_Item
VALUES (999, 9999, 101, 5, 'Plates');


INSERT INTO Restaurant
VALUES (
    1,
    'Duplicate Restaurant',
    '9999999999',
    'duplicate@example.com'
);



SHOW CREATE TABLE Pickup;


USE foodshare_phase3;
SHOW TABLES;

DROP PROCEDURE IF EXISTS add_donation;

DELIMITER $$

CREATE PROCEDURE add_donation(
    IN p_id INT,
    IN p_rest INT,
    IN p_meals INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
        SELECT 'Donation failed' AS message;

    INSERT INTO Food_Donation
    (Donation_ID, Restaurant_ID, Donation_Date, Available_Meals)
    VALUES (p_id, p_rest, CURDATE(), p_meals);

    SELECT 'Donation saved' AS message;
END $$

DELIMITER ;

CALL add_donation(901, 1, 25);

CALL add_donation(902, 999, 25);

SELECT * FROM Food_Donation
WHERE Donation_ID = 901;

CALL add_donation(902, 999, 25);


DROP PROCEDURE IF EXISTS register_recipient;

DELIMITER $$

CREATE PROCEDURE register_recipient(
    IN p_id INT,
    IN p_name VARCHAR(100),
    IN p_phone VARCHAR(20),
    IN p_address VARCHAR(200),
    IN p_city VARCHAR(60)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
        SELECT 'Recipient registration failed' AS message;

    INSERT INTO Recipient
    (Recipient_ID, Recipient_Name, Phone,
     Address, City, Recipient_Type)
    VALUES
    (p_id, p_name, p_phone,
     p_address, p_city, 'Individual');

    SELECT 'Recipient registered successfully' AS message;
END $$

DELIMITER ;

CALL register_recipient(
    904, 'Rahul Sharma', '9876543210',
    'Sector 22', 'Chandigarh'
);

CALL register_recipient(
    904, 'Aman Sharma', '9876543211',
    'Sector 17', 'Chandigarh'
);

SELECT * FROM Recipient
WHERE Recipient_ID = 904;



DROP PROCEDURE IF EXISTS available_donations;

DELIMITER $$

CREATE PROCEDURE available_donations()
BEGIN
    DECLARE id INT;
    DECLARE meals INT;
    DECLARE done INT DEFAULT 0;

    DECLARE cur CURSOR FOR
        SELECT Donation_ID, Available_Meals
        FROM Food_Donation
        WHERE Status = 'Available';

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET done = 1;

    OPEN cur;

    read_loop: LOOP

        FETCH cur INTO id, meals;

        IF done = 1 THEN
            LEAVE read_loop;
        END IF;

        SELECT id AS Donation_ID,
               meals AS Available_Meals;

    END LOOP;

    CLOSE cur;
END $$

DELIMITER ;

CALL available_donations();


DROP PROCEDURE IF EXISTS pending_requests;

DELIMITER $$

CREATE PROCEDURE pending_requests()
BEGIN
    DECLARE id INT;
    DECLARE meals INT;
    DECLARE done INT DEFAULT 0;

    DECLARE cur CURSOR FOR
        SELECT Request_ID, Requested_Meals
        FROM Pickup_Request
        WHERE Request_Status = 'Pending';

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET done = 1;

    OPEN cur;

    read_loop: LOOP

        FETCH cur INTO id, meals;

        IF done = 1 THEN
            LEAVE read_loop;
        END IF;

        SELECT id AS Request_ID,
               meals AS Requested_Meals;

    END LOOP;

    CLOSE cur;
END $$

DELIMITER ;

CALL pending_requests();



DROP FUNCTION IF EXISTS total_meals;

DELIMITER $$

CREATE FUNCTION total_meals(p_rest INT)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE total INT;

    SELECT SUM(Available_Meals) INTO total
    FROM Food_Donation
    WHERE Restaurant_ID = p_rest;

    RETURN IFNULL(total, 0);
END $$

DELIMITER ;

SELECT total_meals(1) AS Total_Meals;
SELECT * FROM Food_Donation
WHERE Restaurant_ID = 1;

SELECT total_meals(1) AS Total_Meals;


DROP FUNCTION IF EXISTS count_requests;

DELIMITER $$

CREATE FUNCTION count_requests(p_donation INT)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE total INT;

    SELECT COUNT(*) INTO total
    FROM Pickup_Request
    WHERE Donation_ID = p_donation;

    RETURN total;
END $$

DELIMITER ;

SELECT count_requests(201) AS Total_Requests;


DROP TRIGGER IF EXISTS check_requested_meals;

DELIMITER $$

CREATE TRIGGER check_requested_meals
BEFORE INSERT ON Pickup_Request
FOR EACH ROW
BEGIN
    DECLARE meals INT;

    SELECT Available_Meals INTO meals
    FROM Food_Donation
    WHERE Donation_ID = NEW.Donation_ID;

    IF NEW.Requested_Meals > meals THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Requested meals exceed available meals';
    END IF;
END $$

DELIMITER ;

INSERT INTO Pickup_Request
VALUES (905, 904, 901, CURDATE(), 10, 'Pending');

SELECT * FROM Pickup_Request
WHERE Request_ID = 905;

INSERT INTO Pickup_Request
VALUES (906, 904, 901, CURDATE(), 100, 'Pending');



DROP TRIGGER IF EXISTS update_donation_status;

DELIMITER $$

CREATE TRIGGER update_donation_status
AFTER UPDATE ON Pickup
FOR EACH ROW
BEGIN
    IF NEW.Pickup_Status = 'Delivered' THEN

        UPDATE Food_Donation
        SET Status = 'Delivered'
        WHERE Donation_ID = NEW.Donation_ID;

    END IF;
END $$

DELIMITER ;

SELECT Donation_ID, Status
FROM Food_Donation
WHERE Donation_ID = 202;


UPDATE Pickup
SET Pickup_Status = 'Delivered'
WHERE Pickup_ID = 701;

SELECT Donation_ID, Status
FROM Food_Donation
WHERE Donation_ID = 202;




