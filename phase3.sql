CREATE DATABASE IF NOT EXISTS StockTradingDB;
USE StockTradingDB;
CREATE TABLE Investor (
PAN_Number CHAR(10) PRIMARY KEY, First_Name VARCHAR(50) NOT NULL,
Last_Name VARCHAR(50) NOT NULL, Date_of_Birth DATE NOT NULL,
Email VARCHAR(100) NOT NULL UNIQUE, Street VARCHAR(100) NOT NULL,
City VARCHAR(50) NOT NULL, State VARCHAR(50) NOT NULL,
Pincode CHAR(6) NOT NULL, Registration_Date DATE NOT NULL,
CHECK (Date_of_Birth <= DATE_SUB(Registration_Date, INTERVAL 18 YEAR))
);
CREATE TABLE Investor_Contact (
Investor_PAN CHAR(10) NOT NULL, Contact_Number VARCHAR(15) NOT NULL,
Contact_Type ENUM('Primary','Alternate') NOT NULL,
PRIMARY KEY (Investor_PAN, Contact_Number),
FOREIGN KEY (Investor_PAN) REFERENCES Investor(PAN_Number)
ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE TABLE KYC_Document (
Investor_PAN CHAR(10) NOT NULL, Document_Type VARCHAR(30) NOT NULL,
Document_Number VARCHAR(30) NOT NULL, Upload_Date DATE NOT NULL,
Verification_Status ENUM('Pending','Verified','Rejected') NOT NULL DEFAULT 'Pending',
Verified_By VARCHAR(100), Verification_Date DATE,
PRIMARY KEY (Investor_PAN, Document_Type),
FOREIGN KEY (Investor_PAN) REFERENCES Investor(PAN_Number)
ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE TABLE Trading_Account (
Trading_Account_Number VARCHAR(16) PRIMARY KEY,
Investor_PAN CHAR(10) NOT NULL UNIQUE, Opening_Date DATE NOT NULL,
Account_Status ENUM('Active','Suspended','Closed') NOT NULL DEFAULT 'Active',
Ledger_Balance DECIMAL(15,2) NOT NULL DEFAULT 0,
FOREIGN KEY (Investor_PAN) REFERENCES Investor(PAN_Number)
ON DELETE RESTRICT ON UPDATE CASCADE
);
CREATE TABLE Demat_Account (
Demat_Account_Number VARCHAR(16) PRIMARY KEY,
Trading_Account_Number VARCHAR(16) NOT NULL UNIQUE,
Depository_Name ENUM('NSDL','CDSL') NOT NULL, Opening_Date DATE NOT NULL,
Status ENUM('Active','Closed') NOT NULL DEFAULT 'Active',
FOREIGN KEY (Trading_Account_Number)
REFERENCES Trading_Account(Trading_Account_Number)
ON DELETE RESTRICT ON UPDATE CASCADE
);
CREATE TABLE Bank_Account (
Bank_Account_Number VARCHAR(20) PRIMARY KEY,
Trading_Account_Number VARCHAR(16) NOT NULL, IFSC_Code CHAR(11) NOT NULL,
Bank_Name VARCHAR(100) NOT NULL, Account_Holder_Name VARCHAR(100) NOT NULL,
Is_Primary BOOLEAN NOT NULL DEFAULT FALSE,
Primary_Marker VARCHAR(16) GENERATED ALWAYS AS
(IF(Is_Primary,Trading_Account_Number,NULL)) STORED UNIQUE,
FOREIGN KEY (Trading_Account_Number)
REFERENCES Trading_Account(Trading_Account_Number)
ON DELETE RESTRICT ON UPDATE RESTRICT
);
CREATE TABLE Exchange (
Exchange_Code VARCHAR(10) PRIMARY KEY, Exchange_Name VARCHAR(100) NOT NULL,
City VARCHAR(50) NOT NULL, Start_Time TIME NOT NULL, End_Time TIME NOT NULL,
CHECK (End_Time > Start_Time)
);
CREATE TABLE Stock (
ISIN CHAR(12) PRIMARY KEY, Company_Name VARCHAR(150) NOT NULL,
Sector VARCHAR(50) NOT NULL, Face_Value DECIMAL(10,2) NOT NULL,
CHECK (Face_Value > 0)
);
CREATE TABLE Stock_Exchange_Listing (
ISIN CHAR(12) NOT NULL, Exchange_Code VARCHAR(10) NOT NULL,
Exchange_Ticker_Symbol VARCHAR(20) NOT NULL, Listing_Date DATE NOT NULL,
PRIMARY KEY (ISIN,Exchange_Code),
FOREIGN KEY (ISIN) REFERENCES Stock(ISIN),
FOREIGN KEY (Exchange_Code) REFERENCES Exchange(Exchange_Code)
);
CREATE TABLE Orders (
Order_ID BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
Investor_PAN CHAR(10) NOT NULL, ISIN CHAR(12) NOT NULL,
Order_Type ENUM('Market','Limit') NOT NULL,
Transaction_Type ENUM('Buy','Sell') NOT NULL,
Quantity_Ordered INT UNSIGNED NOT NULL,
Limit_Price DECIMAL(12,2), Order_Timestamp DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
Order_Status ENUM('Pending','Partially Filled','Filled','Cancelled') NOT NULL DEFAULT 'Pending',
FOREIGN KEY (Investor_PAN) REFERENCES Investor(PAN_Number),
FOREIGN KEY (ISIN) REFERENCES Stock(ISIN),
CHECK (Quantity_Ordered > 0),
CHECK (Order_Type='Market' OR Limit_Price IS NOT NULL),
CHECK (Limit_Price IS NULL OR Limit_Price > 0)
);
CREATE TABLE Trade (
Trade_ID BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
Order_ID BIGINT UNSIGNED NOT NULL, Exchange_Code VARCHAR(10) NOT NULL,
Traded_Quantity INT UNSIGNED NOT NULL, Traded_Price DECIMAL(12,2) NOT NULL,
Trade_Timestamp DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
Brokerage_Charged DECIMAL(10,2) NOT NULL DEFAULT 0,
FOREIGN KEY (Order_ID) REFERENCES Orders(Order_ID),
FOREIGN KEY (Exchange_Code) REFERENCES Exchange(Exchange_Code),
CHECK (Traded_Quantity > 0), CHECK (Traded_Price > 0),
CHECK (Brokerage_Charged >= 0)
);
CREATE TABLE Holding (
Demat_Account_Number VARCHAR(16) NOT NULL, ISIN CHAR(12) NOT NULL,
Quantity_Held INT UNSIGNED NOT NULL, Average_Buy_Price DECIMAL(12,2) NOT NULL,
Last_Updated_Date DATE NOT NULL,
PRIMARY KEY (Demat_Account_Number,ISIN),
FOREIGN KEY (Demat_Account_Number) REFERENCES Demat_Account(Demat_Account_Number),
FOREIGN KEY (ISIN) REFERENCES Stock(ISIN),
CHECK (Quantity_Held >= 0), CHECK (Average_Buy_Price >= 0)
);
CREATE TABLE Watchlist (
Watchlist_ID INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
Investor_PAN CHAR(10) NOT NULL, Watchlist_Name VARCHAR(50) NOT NULL,
Created_Date DATE NOT NULL, UNIQUE (Investor_PAN,Watchlist_Name),
FOREIGN KEY (Investor_PAN) REFERENCES Investor(PAN_Number)
ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE TABLE Watchlist_Stock (
Watchlist_ID INT UNSIGNED NOT NULL, ISIN CHAR(12) NOT NULL,
Added_Date DATE NOT NULL, PRIMARY KEY (Watchlist_ID,ISIN),
FOREIGN KEY (Watchlist_ID) REFERENCES Watchlist(Watchlist_ID)
ON DELETE CASCADE ON UPDATE CASCADE,
FOREIGN KEY (ISIN) REFERENCES Stock(ISIN)
);
CREATE TABLE Fund_Transaction (
Transaction_ID BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
Investor_PAN CHAR(10) NOT NULL,
Transaction_Type ENUM('Deposit','Withdrawal') NOT NULL,
Amount DECIMAL(15,2) NOT NULL,
Transaction_Date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
Status ENUM('Success','Failed','Pending') NOT NULL,
FOREIGN KEY (Investor_PAN) REFERENCES Investor(PAN_Number),
CHECK (Amount > 0)
);

USE StockTradingDB;
INSERT INTO Investor VALUES
('ABCDE1234F','Aarav','Sharma','1998-04-12','aarav@example.test',
'12 Park Road','Chandigarh','Punjab','160001','2024-01-10');
INSERT INTO Investor_Contact VALUES
('ABCDE1234F','9876500001','Primary'),
('ABCDE1234F','9876500002','Alternate');
INSERT INTO KYC_Document VALUES
('ABCDE1234F','PAN','ABCDE1234F','2024-01-10','Verified','Officer A','2024-01-11'),
('ABCDE1234F','Aadhaar','XXXX-XXXX-1234','2024-01-10','Verified','Officer A','2024-01-11');
INSERT INTO Trading_Account VALUES
('TRD000000000001','ABCDE1234F','2024-01-12','Active',50000.00);
INSERT INTO Demat_Account VALUES
('DEM000000000001','TRD000000000001','CDSL','2024-01-12','Active');
INSERT INTO Bank_Account
(Bank_Account_Number,Trading_Account_Number,IFSC_Code,Bank_Name,
Account_Holder_Name,Is_Primary) VALUES
('000123456789','TRD000000000001','SBIN0001234','State Bank of India',
'Aarav Sharma',TRUE);
INSERT INTO Exchange VALUES
('NSE','National Stock Exchange','Mumbai','09:15:00','15:30:00'),
('BSE','Bombay Stock Exchange','Mumbai','09:15:00','15:30:00');
INSERT INTO Stock VALUES
('INE040A01034','HDFC Bank','Banking',1.00),
('INE009A01021','Infosys','Information Technology',5.00);
INSERT INTO Stock_Exchange_Listing VALUES
('INE040A01034','NSE','HDFCBANK','1995-11-08'),
('INE040A01034','BSE','500180','1995-11-08'),
('INE009A01021','NSE','INFY','1993-06-14');
INSERT INTO Orders
(Investor_PAN,ISIN,Order_Type,Transaction_Type,Quantity_Ordered,Limit_Price,Order_Status)
VALUES ('ABCDE1234F','INE040A01034','Limit','Buy',10,1500.00,'Filled');
INSERT INTO Trade
(Order_ID,Exchange_Code,Traded_Quantity,Traded_Price,Brokerage_Charged)
VALUES (1,'NSE',10,1498.50,20.00);
INSERT INTO Holding VALUES
('DEM000000000001','INE040A01034',10,1498.50,'2024-01-15');
INSERT INTO Watchlist VALUES
(1,'ABCDE1234F','Banking Picks','2024-01-13');
INSERT INTO Watchlist_Stock VALUES
(1,'INE040A01034','2024-01-13'),
(1,'INE009A01021','2024-01-13');
INSERT INTO Fund_Transaction
(Investor_PAN,Transaction_Type,Amount,Transaction_Date,Status)
VALUES ('ABCDE1234F','Deposit',50000.00,'2024-01-12 10:00:00','Success');
