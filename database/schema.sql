======

DROP DATABASE IF EXISTS toll_system;
CREATE DATABASE toll_system;
USE toll_system;

CREATE TABLE Vehicle_Owner (
    owner_id   INT AUTO_INCREMENT PRIMARY KEY,
    cnic       VARCHAR(15)  UNIQUE NOT NULL,                 
    full_name  VARCHAR(100) NOT NULL,
    phone      VARCHAR(15)  NOT NULL,
    email      VARCHAR(100) UNIQUE NOT NULL,
    address    TEXT         NOT NULL,
    CONSTRAINT chk_owner_phone
	CHECK (
    phone REGEXP '^03[0-9]{2}-[0-9]{7}$'
	),
    CONSTRAINT chk_owner_cnic
	CHECK (
    cnic IS NULL
    OR cnic REGEXP '^[0-9]{5}-[0-9]{7}-[0-9]$'
	),
    CONSTRAINT chk_owner_email CHECK (email IS NULL OR email LIKE '%_@_%._%')
);

CREATE TABLE Vehicle (
    plate_no          VARCHAR(15) PRIMARY KEY,
    owner_id          INT         NOT NULL,
    make              VARCHAR(50) NOT NULL,
    model             VARCHAR(50) NOT NULL,
    color             VARCHAR(30) NOT NULL,
    registration_city VARCHAR(50) NOT NULL,
    CONSTRAINT fk_vehicle_owner FOREIGN KEY (owner_id)
        REFERENCES Vehicle_Owner(owner_id),
	CONSTRAINT chk_vehicle_plate
	CHECK (plate_no REGEXP '^[A-Z]{3}-[0-9]{4}$')
);

CREATE TABLE RFID_Tag (
    tag_id     VARCHAR(50)   PRIMARY KEY,
    plate_no   VARCHAR(15)   NOT NULL UNIQUE,
    balance    DECIMAL(10,2) NOT NULL DEFAULT 0,
    issue_date DATE          NOT NULL,
    status     VARCHAR(20)   NOT NULL DEFAULT 'Active',
    CONSTRAINT fk_tag_vehicle FOREIGN KEY (plate_no)
        REFERENCES Vehicle(plate_no),
    CONSTRAINT chk_tag_balance CHECK (balance >= 0),
    CONSTRAINT chk_tag_status  CHECK (status IN ('Active','Blocked','Suspended'))
);

CREATE TABLE Toll_Plaza (
    plaza_id     INT AUTO_INCREMENT PRIMARY KEY,
    name         VARCHAR(100) NOT NULL,
    highway_name VARCHAR(100) NOT NULL,
    city         VARCHAR(50)  NOT NULL
);

CREATE TABLE Toll_Lane (
    lane_id     INT AUTO_INCREMENT PRIMARY KEY,
    plaza_id    INT         NOT NULL,
    lane_number INT         NOT NULL,
    lane_type   VARCHAR(20) NOT NULL,
    CONSTRAINT fk_lane_plaza FOREIGN KEY (plaza_id)
        REFERENCES Toll_Plaza(plaza_id),
    CONSTRAINT uq_plaza_lane UNIQUE (plaza_id, lane_number), 
    CONSTRAINT chk_lane_number CHECK (lane_number > 0),
    CONSTRAINT chk_lane_type   CHECK (lane_type IN ('M-Tag','Cash','Hybrid'))
);

CREATE TABLE Toll_Transaction (
    transaction_id  INT AUTO_INCREMENT PRIMARY KEY,
    tag_id          VARCHAR(50)  NOT NULL,
    lane_id         INT          NOT NULL,
    amount_deducted DECIMAL(8,2) NOT NULL,
    `timestamp`     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status          VARCHAR(30)  NOT NULL,
    CONSTRAINT fk_txn_tag  FOREIGN KEY (tag_id)  REFERENCES RFID_Tag(tag_id),
    CONSTRAINT fk_txn_lane FOREIGN KEY (lane_id) REFERENCES Toll_Lane(lane_id),
    CONSTRAINT chk_txn_amount CHECK (amount_deducted >= 0),
    CONSTRAINT chk_txn_status CHECK (status IN ('Success','Failed (Insufficient Funds)'))
);

CREATE TABLE Device (
    device_id       VARCHAR(30)  PRIMARY KEY,
    lane_id         INT          NULL,
    device_type     VARCHAR(50)  NOT NULL,
    gps_coordinates VARCHAR(100) NOT NULL,
    status          VARCHAR(20)  NOT NULL DEFAULT 'Online',
    CONSTRAINT fk_device_lane FOREIGN KEY (lane_id)
        REFERENCES Toll_Lane(lane_id),
    CONSTRAINT chk_device_type   CHECK (device_type IN ('ANPR Camera','Speed Radar')),
    CONSTRAINT chk_device_status CHECK (status IN ('Online','Offline','Maintenance'))
);

CREATE TABLE Violation_Type (
    violation_code  VARCHAR(10)  PRIMARY KEY,       
    description     VARCHAR(200),
    base_fine_amount DECIMAL(8,2) NOT NULL,
    CONSTRAINT chk_vt_fine CHECK (base_fine_amount > 0)
);

CREATE TABLE System_User (
    user_id       INT AUTO_INCREMENT PRIMARY KEY,
    username      VARCHAR(50)  NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role          VARCHAR(30)  NOT NULL,
    CONSTRAINT chk_user_role CHECK (role IN ('Admin','Toll_Operator','Traffic_Police'))
);

CREATE TABLE Traffic_Violation (
    violation_id       INT AUTO_INCREMENT PRIMARY KEY,
    plate_no           VARCHAR(15) NOT NULL,
    device_id          VARCHAR(30) NOT NULL,
    violation_code     VARCHAR(10) NOT NULL,
    `timestamp`        DATETIME    NOT NULL,
    evidence_image_url VARCHAR(255),
    speed_recorded     INT NULL,
    verified_by        INT NULL,
    CONSTRAINT fk_tv_vehicle FOREIGN KEY (plate_no)       REFERENCES Vehicle(plate_no),
    CONSTRAINT fk_tv_device  FOREIGN KEY (device_id)      REFERENCES Device(device_id),
    CONSTRAINT fk_tv_type    FOREIGN KEY (violation_code) REFERENCES Violation_Type(violation_code),
    CONSTRAINT fk_tv_verifier FOREIGN KEY (verified_by)   REFERENCES System_User(user_id),
    CONSTRAINT chk_tv_speed  CHECK (speed_recorded IS NULL OR speed_recorded > 0)
);

CREATE TABLE Fine_Challan (
    challan_id     INT AUTO_INCREMENT PRIMARY KEY,
    violation_id   INT NULL UNIQUE,
    transaction_id INT NULL UNIQUE,
    total_amount   DECIMAL(8,2) NOT NULL,
    issue_date     DATE         NOT NULL,
    due_date       DATE         NOT NULL,
    status         VARCHAR(20)  NOT NULL DEFAULT 'Unpaid',
    CONSTRAINT fk_challan_violation FOREIGN KEY (violation_id)
        REFERENCES Traffic_Violation(violation_id),
    CONSTRAINT fk_challan_txn FOREIGN KEY (transaction_id)
        REFERENCES Toll_Transaction(transaction_id),
    CONSTRAINT chk_challan_amount CHECK (total_amount > 0),
    CONSTRAINT chk_challan_dates  CHECK (due_date >= issue_date),
    CONSTRAINT chk_challan_status CHECK (status IN ('Unpaid','Paid','Overdue')),
    CONSTRAINT chk_challan_source CHECK (
    (violation_id IS NOT NULL AND transaction_id IS NULL)
    OR
    (violation_id IS NULL AND transaction_id IS NOT NULL)
)
);

CREATE TABLE Payment (
    payment_id     INT AUTO_INCREMENT PRIMARY KEY,
    owner_id       INT NOT NULL,
    challan_id     INT NULL UNIQUE,
    tag_id         VARCHAR(50) NULL,
    amount_paid    DECIMAL(10,2) NOT NULL,
    payment_method VARCHAR(50)   NOT NULL,
    `timestamp`    DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_pay_owner   FOREIGN KEY (owner_id)   REFERENCES Vehicle_Owner(owner_id),
    CONSTRAINT fk_pay_challan FOREIGN KEY (challan_id) REFERENCES Fine_Challan(challan_id),
    CONSTRAINT fk_pay_tag     FOREIGN KEY (tag_id)     REFERENCES RFID_Tag(tag_id),
    CONSTRAINT chk_pay_amount CHECK (amount_paid > 0),
    CONSTRAINT chk_pay_method CHECK (payment_method IN ('Credit Card','JazzCash','EasyPaisa','Bank Transfer')),
    CONSTRAINT chk_pay_target CHECK (
        (challan_id IS NOT NULL AND tag_id IS NULL) OR
        (challan_id IS NULL AND tag_id IS NOT NULL)
    )
);


SHOW TABLES;
