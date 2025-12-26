-- =========================================
-- Disaster Relief & Donation Tracker Database
-- =========================================

CREATE DATABASE IF NOT EXISTS disaster_relief_db;
USE disaster_relief_db;

-- =========================================
-- Donor Table
-- =========================================
CREATE TABLE Donor (
    donor_id    INT PRIMARY KEY AUTO_INCREMENT,
    donor_name  VARCHAR(100) NOT NULL,
    donor_type  ENUM('INDIVIDUAL', 'ORGANIZATION') NOT NULL,
    phone       VARCHAR(20),
    email       VARCHAR(100),
    address     VARCHAR(200)
);

-- =========================================
-- Relief Camp Table
-- =========================================
CREATE TABLE ReliefCamp (
    camp_id        INT PRIMARY KEY AUTO_INCREMENT,
    camp_name      VARCHAR(100) NOT NULL,
    location       VARCHAR(150) NOT NULL,
    incharge_name  VARCHAR(100),
    capacity       INT CHECK (capacity >= 0)
);

-- =========================================
-- Supply Item Table
-- =========================================
CREATE TABLE SupplyItem (
    supply_id     INT PRIMARY KEY AUTO_INCREMENT,
    item_name     VARCHAR(100) NOT NULL,
    category      VARCHAR(50),
    unit          VARCHAR(20) NOT NULL,
    is_essential  CHAR(1) CHECK (is_essential IN ('Y', 'N'))
);

-- =========================================
-- Beneficiary Table
-- =========================================
CREATE TABLE Beneficiary (
    beneficiary_id    INT PRIMARY KEY AUTO_INCREMENT,
    beneficiary_name  VARCHAR(100) NOT NULL,
    gender            CHAR(1) CHECK (gender IN ('M', 'F', 'O')),
    age               INT CHECK (age >= 0),
    family_size       INT CHECK (family_size >= 1),
    id_proof_no       VARCHAR(50),
    registered_camp   INT,
    FOREIGN KEY (registered_camp) REFERENCES ReliefCamp(camp_id)
);

-- =========================================
-- Donation Table
-- =========================================
CREATE TABLE Donation (
    donation_id    INT PRIMARY KEY AUTO_INCREMENT,
    donor_id       INT NOT NULL,
    camp_id        INT,
    donation_date  DATE NOT NULL,
    donation_type  ENUM('CASH', 'KIND') NOT NULL,
    cash_amount    DECIMAL(12,2) DEFAULT 0 CHECK (cash_amount >= 0),
    remarks        VARCHAR(255),
    FOREIGN KEY (donor_id) REFERENCES Donor(donor_id),
    FOREIGN KEY (camp_id)  REFERENCES ReliefCamp(camp_id)
);

-- =========================================
-- Donation Detail Table
-- =========================================
CREATE TABLE DonationDetail (
    donation_detail_id  INT PRIMARY KEY AUTO_INCREMENT,
    donation_id         INT NOT NULL,
    supply_id           INT NOT NULL,
    quantity            DECIMAL(10,2) CHECK (quantity > 0),
    estimated_value     DECIMAL(12,2) CHECK (estimated_value >= 0),
    FOREIGN KEY (donation_id) REFERENCES Donation(donation_id),
    FOREIGN KEY (supply_id)   REFERENCES SupplyItem(supply_id)
);

-- =========================================
-- Camp Stock Table
-- =========================================
CREATE TABLE CampStock (
    camp_id             INT NOT NULL,
    supply_id           INT NOT NULL,
    quantity_available  DECIMAL(10,2) DEFAULT 0 CHECK (quantity_available >= 0),
    reorder_level       DECIMAL(10,2) DEFAULT 0 CHECK (reorder_level >= 0),
    PRIMARY KEY (camp_id, supply_id),
    FOREIGN KEY (camp_id)   REFERENCES ReliefCamp(camp_id),
    FOREIGN KEY (supply_id) REFERENCES SupplyItem(supply_id)
);

-- =========================================
-- Distribution Table
-- =========================================
CREATE TABLE Distribution (
    distribution_id    INT PRIMARY KEY AUTO_INCREMENT,
    beneficiary_id     INT NOT NULL,
    camp_id            INT NOT NULL,
    distribution_date  DATE NOT NULL,
    remarks            VARCHAR(255),
    FOREIGN KEY (beneficiary_id) REFERENCES Beneficiary(beneficiary_id),
    FOREIGN KEY (camp_id)        REFERENCES ReliefCamp(camp_id)
);

-- =========================================
-- Distribution Detail Table
-- =========================================
CREATE TABLE DistributionDetail (
    distribution_detail_id  INT PRIMARY KEY AUTO_INCREMENT,
    distribution_id         INT NOT NULL,
    supply_id               INT NOT NULL,
    quantity                DECIMAL(10,2) CHECK (quantity > 0),
    FOREIGN KEY (distribution_id) REFERENCES Distribution(distribution_id),
    FOREIGN KEY (supply_id)       REFERENCES SupplyItem(supply_id)
);

-- =========================================
-- Sample Data Insertion
-- =========================================

INSERT INTO Donor (donor_name, donor_type, phone, email, address) VALUES
('Rahul Sharma', 'INDIVIDUAL', '9876543210', 'rahul@example.com', 'Delhi'),
('Helping Hands NGO', 'ORGANIZATION', '9898989898', 'info@helpinghands.org', 'Mumbai'),
('Global Aid Corp', 'ORGANIZATION', '9123456789', 'contact@globalaid.com', 'Bangalore');

INSERT INTO ReliefCamp (camp_name, location, incharge_name, capacity) VALUES
('Camp A', 'Varanasi', 'Officer A', 500),
('Camp B', 'Patna', 'Officer B', 700);

INSERT INTO SupplyItem (item_name, category, unit, is_essential) VALUES
('Rice', 'Food', 'kg', 'Y'),
('Wheat Flour', 'Food', 'kg', 'Y'),
('Blanket', 'Clothes', 'piece', 'Y'),
('Paracetamol', 'Medicine', 'strip', 'Y'),
('Biscuits', 'Food', 'packet', 'N');

INSERT INTO Beneficiary (beneficiary_name, gender, age, family_size, id_proof_no, registered_camp) VALUES
('Sita Devi', 'F', 40, 5, 'Aadhar123', 1),
('Ram Kumar', 'M', 35, 4, 'Aadhar456', 1),
('Mohan Lal', 'M', 50, 3, 'Aadhar789', 2);

-- =========================================
-- FUNCTIONS, PROCEDURES & TRIGGERS
-- =========================================

DELIMITER //

-- Function to calculate total contribution (cash + kind) of a donor
CREATE FUNCTION total_contribution(did INT)
RETURNS DECIMAL(12,2)
DETERMINISTIC
BEGIN
DECLARE total DECIMAL(12,2);
SELECT SUM(
CASE 
WHEN d.donation_type='CASH' THEN d.cash_amount
ELSE IFNULL(dd.estimated_value,0)
END
) INTO total
FROM Donation d
LEFT JOIN DonationDetail dd ON d.donation_id=dd.donation_id
WHERE d.donor_id=did;
RETURN IFNULL(total,0);
END//

-- Function to find available quantity of a supply in a camp
CREATE FUNCTION camp_supply_balance(cid INT, sid INT)
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
DECLARE q DECIMAL(10,2);
SELECT quantity_available INTO q 
FROM CampStock 
WHERE camp_id=cid AND supply_id=sid;
RETURN IFNULL(q,0);
END//

-- Procedure to add a kind donation and update details
CREATE PROCEDURE add_kind_donation(
IN did INT,
IN cid INT,
IN ddate DATE,
IN sid INT,
IN qty DECIMAL(10,2),
IN value DECIMAL(12,2)
)
BEGIN
INSERT INTO Donation(donor_id,camp_id,donation_date,donation_type,cash_amount,remarks)
VALUES(did,cid,ddate,'KIND',0,'Kind donation');
INSERT INTO DonationDetail(donation_id,supply_id,quantity,estimated_value)
VALUES(LAST_INSERT_ID(),sid,qty,value);
END//

-- Procedure to show full history of a beneficiary
CREATE PROCEDURE beneficiary_history(IN bid INT)
BEGIN
SELECT d.distribution_id,d.distribution_date,rc.camp_name,si.item_name,dd.quantity
FROM Distribution d
JOIN DistributionDetail dd ON d.distribution_id=dd.distribution_id
JOIN ReliefCamp rc ON d.camp_id=rc.camp_id
JOIN SupplyItem si ON dd.supply_id=si.supply_id
WHERE d.beneficiary_id=bid
ORDER BY d.distribution_date;
END//

-- Procedure to distribute supplies and auto-update stock through trigger
CREATE PROCEDURE give_supply(
IN bid INT,
IN cid INT,
IN sid INT,
IN qty DECIMAL(10,2),
IN ddate DATE
)
BEGIN
INSERT INTO Distribution(beneficiary_id,camp_id,distribution_date,remarks)
VALUES(bid,cid,ddate,'Distributed via procedure');
INSERT INTO DistributionDetail(distribution_id,supply_id,quantity)
VALUES(LAST_INSERT_ID(),sid,qty);
END//

-- Cursor-based procedure to show camps with low stock
CREATE PROCEDURE check_low_stock()
BEGIN
DECLARE done INT DEFAULT 0;
DECLARE camp_name_val VARCHAR(100);
DECLARE item_name_val VARCHAR(100);
DECLARE cur CURSOR FOR
SELECT rc.camp_name,si.item_name
FROM CampStock cs
JOIN ReliefCamp rc ON cs.camp_id=rc.camp_id
JOIN SupplyItem si ON cs.supply_id=si.supply_id
WHERE si.is_essential='Y' AND cs.quantity_available < cs.reorder_level;
DECLARE CONTINUE HANDLER FOR NOT FOUND SET done=1;
OPEN cur;
read_loop: LOOP
FETCH cur INTO camp_name_val,item_name_val;
IF done=1 THEN LEAVE read_loop; END IF;
SELECT camp_name_val AS camp_name,item_name_val AS item_shortage;
END LOOP;
CLOSE cur;
END//

-- Trigger to auto-reduce stock after a distribution
CREATE TRIGGER reduce_stock_after_distribution
AFTER INSERT ON DistributionDetail
FOR EACH ROW
BEGIN
UPDATE CampStock 
SET quantity_available = quantity_available - NEW.quantity
WHERE supply_id = NEW.supply_id
AND camp_id = (SELECT camp_id FROM Distribution WHERE distribution_id = NEW.distribution_id);
END//

-- Trigger to ensure stock rows have no NULL values
CREATE TRIGGER create_stock_if_missing
BEFORE INSERT ON CampStock
FOR EACH ROW
BEGIN
SET NEW.quantity_available = IFNULL(NEW.quantity_available,0);
SET NEW.reorder_level = IFNULL(NEW.reorder_level,0);
END//

DELIMITER ;

-- Query: Total donations (cash + in-kind value) received by each camp
SELECT 
    rc.camp_id,
    rc.camp_name,
    COALESCE(SUM(
        CASE 
            WHEN d.donation_type = 'CASH' THEN d.cash_amount
            ELSE 0
        END
    ),0) AS total_cash,
    COALESCE(SUM(
        CASE 
            WHEN d.donation_type = 'KIND' THEN dd.estimated_value
            ELSE 0
        END
    ),0) AS total_in_kind_value,
    COALESCE(SUM(
        CASE 
            WHEN d.donation_type = 'CASH' THEN d.cash_amount
            ELSE dd.estimated_value
        END
    ),0) AS grand_total_value
FROM ReliefCamp rc
LEFT JOIN Donation d 
       ON rc.camp_id = d.camp_id
LEFT JOIN DonationDetail dd 
       ON d.donation_id = dd.donation_id
GROUP BY rc.camp_id, rc.camp_name
ORDER BY rc.camp_id;

-- Query: Top 5 donors by total contribution
SELECT 
    dn.donor_id,
    dn.donor_name,
    SUM(
        CASE 
            WHEN d.donation_type = 'CASH' THEN d.cash_amount
            ELSE IFNULL(dd.estimated_value,0)
        END
    ) AS total_contribution
FROM Donor dn
JOIN Donation d 
     ON dn.donor_id = d.donor_id
LEFT JOIN DonationDetail dd 
       ON d.donation_id = dd.donation_id
GROUP BY dn.donor_id, dn.donor_name
ORDER BY total_contribution DESC
LIMIT 5;

-- Query: Beneficiaries who received aid more than once
SELECT 
    b.beneficiary_id,
    b.beneficiary_name,
    COUNT(d.distribution_id) AS times_help_received
FROM Beneficiary b
JOIN Distribution d 
     ON b.beneficiary_id = d.beneficiary_id
GROUP BY b.beneficiary_id, b.beneficiary_name
HAVING COUNT(d.distribution_id) > 1
ORDER BY times_help_received DESC;

-- Query: Supplies distributed per camp on a specific date
SELECT 
    rc.camp_id,
    rc.camp_name,
    si.item_name,
    SUM(dd.quantity) AS total_quantity_distributed
FROM Distribution dist
JOIN ReliefCamp rc 
     ON dist.camp_id = rc.camp_id
JOIN DistributionDetail dd 
     ON dist.distribution_id = dd.distribution_id
JOIN SupplyItem si 
     ON dd.supply_id = si.supply_id
WHERE dist.distribution_date = '2025-11-11'
GROUP BY rc.camp_id, rc.camp_name, si.item_name
ORDER BY rc.camp_id, si.item_name;

-- Query: Camps with shortage of essential supplies
SELECT 
    rc.camp_id,
    rc.camp_name,
    si.item_name,
    cs.quantity_available,
    cs.reorder_level
FROM CampStock cs
JOIN ReliefCamp rc 
     ON cs.camp_id = rc.camp_id
JOIN SupplyItem si 
     ON cs.supply_id = si.supply_id
WHERE si.is_essential = 'Y'
  AND cs.quantity_available < cs.reorder_level
ORDER BY rc.camp_id, si.item_name;