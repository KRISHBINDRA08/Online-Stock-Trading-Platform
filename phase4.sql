USE StockTradingDB;
DELIMITER //
CREATE PROCEDURE sp_generate
_portfolio
valuation
_
_
IN p_
investor
_pan CHAR(10)
cursor(
)
BEGIN
DECLARE v
done INT DEFAULT 0;
_
DECLARE v
DECLARE v
demat
_
_
no VARCHAR(16);
_
isin CHAR(12);
DECLARE v
_
company VARCHAR(150);
DECLARE v
_qty INT UNSIGNED;
DECLARE v
_
avg_price DECIMAL(12,2);
DECLARE v
_
ltp DECIMAL(12,2);
DECLARE v
_
invested DECIMAL(15,2);
DECLARE v
current
_
_
val DECIMAL(15,2);
DECLARE v
_pnl DECIMAL(15,2);
DECLARE v
total
_
_
invested DECIMAL(15,2) DEFAULT 0.00;
DECLARE v
total
_
_
current DECIMAL(15,2) DEFAULT 0.00;
DECLARE cur
_
holdings CURSOR FOR
SELECT h.ISIN, s.Company_
Name, h.Quantity_
Held, h.Average
_
Buy_
Price
FROM Holding h
JOIN Stock s ON h.ISIN = s.ISIN
WHERE h.Demat
Account
Number = v
demat
_
_
_
_
no AND h.Quantity_
Held > 0;
DECLARE CONTINUE HANDLER FOR NOT FOUND SET v
done = 1;
_
DECLARE EXIT HANDLER FOR SQLEXCEPTION
BEGIN
DROP TEMPORARY TABLE IF EXISTS tmp_portfolio
_
report;
RESIGNAL;
END;
SELECT d.Demat
Account
_
Number INTO v
demat
_
_
_
no
FROM Trading_
Account t
JOIN Demat
_
Account d ON t.Trading_
Account
_
Number = d.Trading_
Account
_
WHERE t.Investor
_
PAN = p_
investor
_pan;
Number
IF v
demat
no IS NULL THEN
_
_
SIGNAL SQLSTATE '45000'
SET MESSAGE
TEXT =
_
Investor PAN.
'
;
END IF;
DROP TEMPORARY TABLE IF EXISTS tmp_portfolio
_
CREATE TEMPORARY TABLE tmp_portfolio
_
report (
ISIN VARCHAR(12),
report;
Company_
Name VARCHAR(150),
Qty_
Held INT,
Avg_
Buy_
Price DECIMAL(12,2),
Latest
Market
_
Invested
_
Price DECIMAL(12,2),
_
Value DECIMAL(15,2),
Current
_
Value DECIMAL(15,2),
Unrealized
_
PnL DECIMAL(15,2)
'Error: No active Demat account found for the given
);
USE StockTradingDB;
DELIMITER //
CREATE PROCEDURE sp_
cancel
IN p_
cutoff
_
expired
limit
orders
_
_
_
_
timestamp DATETIME,
OUT p_
cancelled
count INT
_
)
BEGIN
DECLARE v
done INT DEFAULT 0;
_
DECLARE v
order
id BIGINT UNSIGNED;
_
_
DECLARE v
_pan CHAR(10);
DECLARE v
_
isin CHAR(12);
DECLARE v
_qty INT UNSIGNED;
cursor(
DECLARE cur
_pending_
orders CURSOR FOR
SELECT Order
ID, Investor
_
_
PAN, ISIN, Quantity_
Ordered
FROM Orders
WHERE Order
_
AND Order
Type =
Status =
'Limit'
AND Order
_
'Pending'
_
Timestamp < p_
cutoff
_
timestamp;
DECLARE CONTINUE HANDLER FOR NOT FOUND SET v
done = 1;
_
DECLARE EXIT HANDLER FOR SQLEXCEPTION
BEGIN
ROLLBACK;
RESIGNAL;
END;
IF p_
cutoff
_
timestamp IS NULL THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE
TEXT =
_
'Error: Cutoff timestamp cannot be NULL.
'
;
END IF;
SET p_
cancelled
count = 0;
_
START TRANSACTION;
OPEN cur
_pending_
orders;
cancel
_
loop: LOOP
FETCH cur
_pending_
orders INTO v
IF v
done = 1 THEN
order
id, v
_
_
_pan, v
isin, v
_
_qty;
_
LEAVE cancel
_
loop;
END IF;
UPDATE Orders
SET Order
Status =
'Cancelled'
_
WHERE Order
ID = v
order
id
_
AND Order
_
Status =
_
_
'Pending'
;
SET p_
cancelled
_
count = p_
cancelled
count + ROW
_
_
END LOOP;
COUNT();
CLOSE cur
_pending_
orders;
COMMIT;
END //
DELIMITER ;

USE StockTradingDB;
DELIMITER //
CREATE PROCEDURE sp_
open
_
trading_
and
_
IN p_
investor
_pan CHAR(10),
IN p_
trading_
acc
_
no VARCHAR(16),
IN p_
demat
acc
_
_
no VARCHAR(16),
IN p_
depository ENUM('NSDL'
,
OUT p_
status
_
msg VARCHAR(120)
demat
_
account(
'CDSL'),
)
BEGIN
DECLARE v
investor
exists INT DEFAULT 0;
_
_
DECLARE v
DECLARE v
verified
_
_
kyc
count INT DEFAULT 0;
_
_
existing_
trading INT DEFAULT 0;
DECLARE EXIT HANDLER FOR SQLEXCEPTION
BEGIN
ROLLBACK;
SET p_
status
creation. Rolled back.
_
msg =
'FAILED: Database error occurred during account
'
;
END;
START TRANSACTION;
SELECT COUNT(*) INTO v
investor
exists
_
_
FROM Investor WHERE PAN
_
Number = p_
investor
_pan;
IF v
investor
exists = 0 THEN
_
_
SIGNAL SQLSTATE '45000'
SET MESSAGE
TEXT =
'BR-1 Violation: Investor PAN does not exist.
'
;
_
END IF;
SELECT COUNT(*) INTO v
verified
_
_
kyc
_
FROM KYC
Document
count
_
WHERE Investor
_
PAN = p_
investor
_pan AND Verification
_
Status =
'Verified'
;
IF v
verified
_
_
kyc
count = 0 THEN
_
SIGNAL SQLSTATE '45000'
SET MESSAGE
TEXT =
'BR-2 Violation: At least one Verified KYC document
_
is required.
'
;
END IF;
SELECT COUNT(*) INTO v
_
existing_
trading
FROM Trading_
Account WHERE Investor
_
PAN = p_
investor
_pan;
IF v
_
existing_
trading > 0 THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE
TEXT =
_
'
'R2 Violation: Investor already holds a Trading
Account.
;
END IF;
Ledger
INSERT INTO Trading_
Account (
Trading_
Account
Number, Investor
_
_
PAN, Opening_
Date, Account
_
Balance
Status,
_
) VALUES (
  USE StockTradingDB;
DELIMITER //
CREATE PROCEDURE sp_process
fund
_
IN p_
investor
_pan CHAR(10),
IN p_
txn
_
type ENUM('Deposit'
,
IN p_
amount DECIMAL(15,2),
INOUT p_
new
_
balance DECIMAL(15,2)
_
transaction(
'Withdrawal'),
)
BEGIN
DECLARE v
DECLARE v
_
trading_
acc VARCHAR(16);
acc
_
_
status ENUM('Active'
,
'Suspended'
,
'Closed');
DECLARE v
curr
_
_
balance DECIMAL(15,2);
DECLARE v
_primary_
bank VARCHAR(20);
DECLARE EXIT HANDLER FOR SQLEXCEPTION
BEGIN
ROLLBACK;
RESIGNAL;
END;
IF p_
amount IS NULL OR p_
amount <= 0 THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE
TEXT =
_
'Invalid Amount: Transaction amount must be greater
than zero.
'
;
END IF;
START TRANSACTION;
SELECT Trading_
Account
Number, Account
_
_
Status, Ledger
_
INTO v
_
trading_
acc, v
acc
status, v
curr
balance
_
_
_
_
FROM Trading_
Account
Balance
WHERE Investor
_
PAN = p_
investor
_pan
FOR UPDATE;
IF v
_
trading_
acc IS NULL THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE
TEXT =
_
'Error: Trading account not found for investor.
'
;
END IF;
IF v
acc
status <> 'Active' THEN
_
_
SIGNAL SQLSTATE '45000'
SET MESSAGE
'
TEXT =
_
'Error: Fund transfers allowed only on Active
trading accounts.
;
END IF;
SELECT Bank
Account
_
Number INTO v
_
_primary_
bank
FROM Bank
Account
_
WHERE Trading_
Account
Number = v
_
_
trading_
acc AND Is
_
Primary = TRUE
LIMIT 1;
IF v
_primary_
bank IS NULL THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE
TEXT =
_
'BR-4 Violation: No primary bank account linked for
fund transfer.
'
;
USE StockTradingDB;
DELIMITER //
CREATE FUNCTION fn
calculate
_
brokerage(
_
p_qty INT UNSIGNED,
p_price DECIMAL(12,2)
)
RETURNS DECIMAL(10,2)
DETERMINISTIC
NO SQL
BEGIN
DECLARE v
_
turnover DECIMAL(15,2);
DECLARE v
_
fee DECIMAL(10,2);
IF p_qty IS NULL OR p_price IS NULL OR p_qty <= 0 OR p_price <= 0 THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE
TEXT =
_
'Invalid Input: Traded quantity and price must be
positive.
'
;
END IF;
SET v
SET v
_
turnover = p_qty * p_price;
_
fee = ROUND(v
_
turnover * 0.0005, 2);
IF v
fee > 20.00 THEN
_
SET v
fee = 20.00;
_
END IF;
RETURN v
fee;
_
END //
DELIMITER ;
USE StockTradingDB;
DELIMITER //
CREATE FUNCTION fn
_get
_
p_
investor
_pan CHAR(10),
p_
isin CHAR(12)
available
_
holding_qty(
)
RETURNS INT UNSIGNED
READS SQL DATA
BEGIN
DECLARE v
_qty INT UNSIGNED DEFAULT 0;
DECLARE CONTINUE HANDLER FOR NOT FOUND SET v
_qty = 0;
IF p_
investor
_pan IS NULL OR p_
isin IS NULL THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE
TEXT =
_
'Invalid Input: Investor PAN and Stock ISIN are
required.
'
;
END IF;
SELECT COALESCE(h.Quantity_
Held, 0) INTO v
_qty
FROM Trading_
Account t
JOIN Demat
_
Account d ON t.Trading_
Account
JOIN Holding h ON d.Demat
Account
_
_
WHERE t.Investor
_
PAN = p_
investor
_pan
AND h.ISIN = p_
isin
AND d.Status =
'Active'
;
_
Number = d.Trading_
Account
Number = h.Demat
Account
Number
_
_
Number
_
RETURN v
_qty;
END //
DELIMITER ;
USE StockTradingDB;
DELIMITER //
CREATE TRIGGER trg_
before
BEFORE INSERT ON Orders
order
insert
validate
_
_
_
FOR EACH ROW
BEGIN
DECLARE v
DECLARE v
DECLARE v
acc
_
_
status ENUM('Active'
,
'Suspended'
_
listing_
count INT DEFAULT 0;
held
_
_qty INT UNSIGNED DEFAULT 0;
,
'Closed');
SELECT Account
_
Status INTO v
acc
_
_
status
FROM Trading_
Account
WHERE Investor
PAN = NEW.Investor
_
_
PAN;
IF v
acc
status IS NULL OR v
acc
status <> 'Active' THEN
_
_
SIGNAL SQLSTATE '45000'
_
_
SET MESSAGE
TEXT =
_
'BR-5 Violation: Orders allowed only when Trading
Account is Active.
'
;
END IF;
SELECT COUNT(*) INTO v
_
listing_
count
FROM Stock
_
Exchange
_
Listing
WHERE ISIN = NEW.ISIN;
IF v
_
listing_
count = 0 THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE
TEXT =
_
'BR-6/BR-9 Violation: Stock is not listed on any
recognised Exchange.
'
;
END IF;
IF NEW.Transaction
_
Type =
SET v
held
_
_qty = fn
_get
_
IF NEW.Quantity_
Ordered > v
SIGNAL SQLSTATE '45000'
SET MESSAGE
TEXT =
'Sell' THEN
available
_
holding_qty(NEW.Investor
_
PAN, NEW.ISIN);
held
_
_qty THEN
_
'BR-15 Violation: Sell Quantity_
Ordered exceeds
available Holding.
'
;
END IF;
END IF;
END //
DELIMITER ;
USE StockTradingDB;
DELIMITER //
CREATE TRIGGER trg_
after
trade
insert
_
_
_
AFTER INSERT ON Trade
sync
FOR EACH ROW
BEGIN
DECLARE v
_pan CHAR(10);
DECLARE v
_
isin CHAR(12);
DECLARE v
txn
_
_
type ENUM('Buy'
,
'Sell');
DECLARE v
_
DECLARE v
ord
_qty INT UNSIGNED;
cum
traded INT UNSIGNED DEFAULT 0;
DECLARE v
DECLARE v
_
_
_
trading_
acc VARCHAR(16);
demat
_
_
acc VARCHAR(16);
DECLARE v
DECLARE v
old
_
_qty INT UNSIGNED DEFAULT 0;
old
_
_
avg DECIMAL(12,2) DEFAULT 0.00;
DECLARE v
DECLARE v
DECLARE v
new
_
_qty INT UNSIGNED;
new
_
_
avg DECIMAL(12,2);
trade
_
_
val DECIMAL(15,2);
SELECT Investor
PAN, ISIN, Transaction
_
_
Type, Quantity_
Ordered
INTO v
_pan, v
isin, v
txn
_
_
_
type, v
ord
_
_qty
FROM Orders WHERE Order
ID = NEW.Order
ID;
_
_
SELECT COALESCE(SUM(Traded
_Quantity), 0) INTO v
cum
_
_
FROM Trade WHERE Order
ID = NEW.Order
ID;
_
_
traded
IF v
cum
traded > v
ord
_qty THEN
_
_
_
SIGNAL SQLSTATE '45000'
SET MESSAGE
TEXT =
_
'BR-7 Violation: Cumulative Traded
_Quantity exceeds
Quantity_
Ordered.
END IF;
'
;
UPDATE Orders
SET Order
_
Status = IF(v
cum
_
_
WHERE Order
ID = NEW.Order
ID;
_
_
traded = v
ord
_
_qty,
'Filled'
,
'Partially Filled')
SELECT t.Trading_
Account
INTO v
_
trading_
acc, v
_
_
FROM Trading_
Account t
JOIN Demat
Number, d.Demat
Account
_
_
_
demat
acc
Number
_
Account d ON t.Trading_
Account
_
Number = d.Trading_
Account
_
Number
WHERE t.Investor
PAN = v
_
_pan;
SET v
trade
val = NEW.Traded
_
_
_Quantity * NEW.Traded
_
Price;
SELECT Quantity_
Held, Average
_
Buy_
Price INTO v
old
_
_qty, v
old
_
_
FROM Holding
avg
WHERE Demat
Account
Number = v
demat
acc AND ISIN = v
_
_
_
_
_
isin;
IF v
txn
_
_
type =
'Buy' THEN
IF v
old
_
_qty IS NULL OR v
old
_
_qty = 0 THEN
INSERT INTO Holding (Demat
Account
_
_
Number, ISIN, Quantity_
Held,
Average
_
Buy_
Price, Last
_
Updated
_
Date)
VALUES (v
demat
acc, v
isin, NEW.Traded
_
_
_
_Quantity, NEW.Traded
_
DATE(NEW.Trade
_
Timestamp))
