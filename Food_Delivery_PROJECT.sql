-- Food Delivery Data Analytics & Data Quality Pipeline
------------------------------------------------------------------
-- 1. DATABASE
------------------------------------------------------------------
-- CREATE TABLE
CREATE TABLE Customers (
    customer_id NUMBER PRIMARY KEY,
    first_name VARCHAR2(100) NOT NULL,
    second_name VARCHAR2(100),
    phone_number VARCHAR2(12) NOT NULL UNIQUE,
    email VARCHAR2(100) NOT NULL UNIQUE,
    address VARCHAR2(100) NOT NULL
);

------------------------------------------------------------------
-- fe ORACLE INSERT, UPDATE, and DELETE btkon msh final changes l7d ma n3ml COMMIT
-- INSERT
INSERT INTO Customers 
    (customer_id, first_name, second_name, phone_number, email, address)
VALUES
    (1, 'Basmala', 'Essam', '201010101010', 'basmala@example.com', 'Mansoura');
    
INSERT INTO Customers 
    (customer_id, first_name, second_name, phone_number, email, address)
VALUES
    (2, 'Sama', 'Essam', '201020202020', 'sama@example.com', 'Cairo');

SELECT * FROM Customers;
  
SELECT *
FROM Customers
WHERE customer_id = 2;

SELECT first_name, email
FROM Customers;

SELECT *
FROM Customers
ORDER BY first_name ASC;

SELECT address
FROM Customers
WHERE customer_id = 2;

------------------------------------------------------------------
-- UPDATE
UPDATE Customers
SET address = 'Alexandria'
WHERE customer_id = 2;

SELECT first_name, email
FROM Customers
WHERE address='Alexandria'
AND customer_id = 2;

SELECT customer_id, first_name, address
FROM Customers
WHERE address = 'Mansoura'
OR address = 'Alexandria';
-- WHERE address IN ('Mansoura', 'Alexandria');

------------------------------------------------------------------
-- DELETE
SELECT * FROM Customers
WHERE CUSTOMER_ID = 2;

DELETE FROM Customers
WHERE customer_id = 2;

SELECT * FROM Customers;

------------------------------------------------------------------
CREATE TABLE Restaurants (
    restaurant_id NUMBER PRIMARY KEY,
    restaurant_name VARCHAR2(100) NOT NULL,
    address VARCHAR2(100) NOT NULL,
    contact VARCHAR2(100) NOT NULL UNIQUE,
    status VARCHAR2(100) DEFAULT 'Active' NOT NULL
);

INSERT INTO Restaurants
    (restaurant_id, restaurant_name, address, contact, status)
VALUES
    (1, 'KOKY', 'Mansoura', '201030303030', 'Active');
    
INSERT INTO Restaurants
    (restaurant_id, restaurant_name, address, contact, status)
VALUES
    (2, 'BOFTIEK', 'Cairo', '201040404040', 'Inactive');
    
SELECT * FROM Restaurants;

------------------------------------------------------------------

CREATE TABLE Menu_Items (
    item_id NUMBER PRIMARY KEY,
    restaurant_id NUMBER NOT NULL,
    item_name VARCHAR2(100) NOT NULL,
    price NUMBER(8,2) NOT NULL
);

INSERT INTO Menu_Items
    (item_id, restaurant_id, item_name, price)
VALUES
    (1, 1, 'fried chicken', 200);

INSERT INTO Menu_Items
    (item_id, restaurant_id, item_name, price)
VALUES
    (2, 2, 'pizza', 300);
    
SELECT * FROM Menu_Items;

------------------------------------------------------------------

CREATE TABLE Orders (
    order_id NUMBER PRIMARY KEY,
    customer_id NUMBER NOT NULL,
    order_status VARCHAR2(100) DEFAULT 'Pending' NOT NULL,
    order_timestamp DATE DEFAULT SYSDATE NOT NULL,
    delivery_location VARCHAR2(100) NOT NULL,
    delivery_contact_phone VARCHAR2(12) NOT NULL
);

INSERT INTO Orders 
    (order_id, customer_id, order_status, delivery_location, delivery_contact_phone) -- el order_timestamp msh mwgod 3shan hya5d default el system
VALUES
    (1, 1, 'Delivered', 'Benha', '201010101010');
    
INSERT INTO Orders 
    (order_id, customer_id, order_status, delivery_location, delivery_contact_phone)
VALUES
    (2, 1, 'Pending', 'Mansoura', '201020202020');
    
SELECT * FROM Orders;

SELECT TO_CHAR(order_timestamp, 'DD-MON-YY HH:MI:SS AM')
FROM Orders;
------------------------------------------------------------------

CREATE TABLE Order_Items (
    order_item_id NUMBER PRIMARY KEY,
    order_id NUMBER NOT NULL,
    item_id NUMBER NOT NULL,
    quantity NUMBER NOT NULL,
    unit_price NUMBER(8, 2) NOT NULL
);

SELECT item_id, item_name, price
FROM Menu_Items;

INSERT INTO Order_Items 
    (order_item_id, order_id, item_id, quantity, unit_price)
VALUES
    (1, 1, 1, 2, 200);

INSERT INTO Order_Items 
    (order_item_id, order_id, item_id, quantity, unit_price)
VALUES
    (2, 2, 2, 1, 300);
    
SELECT * FROM Order_Items;

SELECT O.order_id, O.order_status, MI.item_name, OI.quantity, OI.unit_price, OI.quantity * OI.unit_price AS item_total
FROM Orders O
LEFT JOIN Order_Items OI
    ON O.order_id = OI.order_id
LEFT JOIN Menu_Items MI
    ON OI.item_id = MI.item_id;
    
/*
while using GROUP BY:
any column fe SELECT lazm ykon fe arithmetic function zy SUM aw fe GROUP BY
*/
SELECT O.order_id, O.order_status, SUM(OI.quantity*OI.unit_price) AS order_total
FROM Orders O
LEFT JOIN Order_Items OI
    ON O.order_id = OI.order_id
GROUP BY O.order_status, O.order_id

HAVING SUM(OI.quantity * OI.unit_price) > 350; 
-- HAVING to filterate el groups b3d GROUP BY
-- WHERE to filterate el rows before grouping

------------------------------------------------------------------
-- 2. PRIMARY DATA QUALITY CHECKS
------------------------------------------------------------------
-- ORDER without ITEMS
SELECT O.order_id 
FROM Orders O
LEFT JOIN Order_Items OI
    ON O.order_id = OI.order_id
WHERE OI.order_id IS NULL;

-- ITEM not used in any ORDER
SELECT MI.item_id
FROM Menu_Items MI
LEFT JOIN Order_Items OI
    ON MI.item_id = OI.item_id
WHERE OI.item_id IS NULL;

-- QUANTITY <= 0 le ay ORDER ITEM
SELECT order_item_id, quantity
FROM Order_Items
WHERE quantity <= 0;

------------------------------------------------------------------
-- 3. CONSTRAINTS
------------------------------------------------------------------
-- ALTER TABLE (ADD CONSTRAINTS)
-- mkn asln n add el constraints fe CREATE TABLE mn el awl mn gher ADD bnktb CONSTRAINT 3ala tol
ALTER TABLE Order_Items
ADD CONSTRAINT quantity_positive_ck 
    CHECK (quantity > 0);

ALTER TABLE Order_Items
ADD CONSTRAINT unit_price_positive_check 
    CHECK (unit_price >= 0); -- el price mmkn ykon 0 bs msh be el saleb

ALTER TABLE Order_Items
ADD CONSTRAINT fk_items_orders
    FOREIGN KEY (order_id)
    REFERENCES Orders(order_id);
    
ALTER TABLE Order_Items
ADD CONSTRAINT fk_items_menu
    FOREIGN KEY (item_id)
    REFERENCES Menu_Items(item_id);

/*
SELECT * FROM Order_Items;
INSERT INTO Order_Items 
    (order_item_id, order_id, item_id, quantity, unit_price)
VALUES
    (3, 999, 1, 3, 300); -- 999 is an intended test: expected error
*/

ALTER TABLE Orders 
ADD CONSTRAINT fk_orders_customers
    FOREIGN KEY (customer_id)
    REFERENCES Customers(customer_id);
 
ALTER TABLE Menu_Items
ADD CONSTRAINT fk_items_restaurants
    FOREIGN KEY (restaurant_id)
    REFERENCES Restaurants(restaurant_id);
    
------------------------------------------------------------------
-- 4. ANALYTICS
------------------------------------------------------------------
-- num of orders depending on the status
SELECT order_status, COUNT(order_id) AS order_status_cnt
FROM Orders
GROUP BY order_status;

-- order total depending on status
-- DISTINCT here to count el order nfsh marra w7da 3shan lw el order fieh aktr mn item el JOIN ht3dh mrtien
SELECT O.order_status, COUNT(DISTINCT O.order_id) AS order_status_cnt, SUM(OI.quantity*OI.unit_price) AS order_total
FROM Orders O
LEFT JOIN Order_Items OI
    ON O.order_id = OI.order_id
WHERE O.order_status = 'Delivered'
GROUP BY O.order_status;

-- order total for every restaurant depending on the status
SELECT 
    R.restaurant_name, 
    O.order_status, 
    COUNT(DISTINCT O.order_id) AS order_status_cnt, 
    SUM(OI.quantity*OI.unit_price) AS order_total
FROM Orders O
LEFT JOIN Order_Items OI
    ON O.order_id = OI.order_id
LEFT JOIN Menu_Items MI
    ON OI.item_id = MI.item_id
LEFT JOIN Restaurants R
    ON MI.restaurant_id = R.restaurant_id
WHERE O.order_status = 'Delivered'
GROUP BY O.order_status, R.restaurant_name;

-- the top seller items depending on quantity
SELECT MI.item_name, SUM(OI.quantity) AS total_quantity_sold
FROM Orders O
LEFT JOIN Order_Items OI
    ON O.order_id = OI.order_id
LEFT JOIN Menu_Items MI
    ON OI.item_id = MI.item_id
WHERE O.order_status = 'Delivered'
GROUP BY MI.item_name;

-- num of orders for every customer
SELECT C.customer_id, COUNT(DISTINCT O.order_id) AS orders_cnt
FROM Orders O
LEFT JOIN Customers C
    ON O.customer_id = C.customer_id
GROUP BY C.customer_id;

-- avg el order
WITH order_sum AS (
    SELECT O.order_id,
        SUM(OI.quantity*OI.unit_price) AS item_total
    FROM Orders O
    LEFT JOIN Order_Items OI
        ON O.order_id = OI.order_id
    WHERE O.order_status = 'Delivered'
    GROUP BY O.order_id
)
SELECT
    AVG(item_total) AS avg_order
FROM order_sum;

-- num of orders and total price for each customer
SELECT 
    O.customer_id,
    C.first_name,
    C.second_name,
    COUNT(DISTINCT O.order_id) AS orders_cnt,
    SUM(OI.quantity*OI.unit_price) AS total_revenue
FROM Orders O
LEFT JOIN Order_Items OI
    ON O.order_id = OI.order_id
LEFT JOIN Customers C
    ON O.customer_id = C.customer_id
WHERE O.order_status = 'Delivered'
GROUP BY O.customer_id, C.first_name, C.second_name; 
-- added first w second name to GROUP BY 3shan mwgodeen fe SELECT w msh fe Arithmetic Function

-- num of the orders w el revenue for each restaurants
SELECT
    R.restaurant_id,
    R.restaurant_name,
    COUNT(DISTINCT O.order_id) AS orders_cnt,
    SUM(OI.quantity*OI.unit_price) AS total_revenue
FROM Orders O
LEFT JOIN Order_Items OI
    ON O.order_id = OI.order_id
LEFT JOIN Menu_Items MI
    ON OI.item_id = MI.item_id
LEFT JOIN Restaurants R
    ON MI.restaurant_id = R.restaurant_id
WHERE O.order_status = 'Delivered'
GROUP BY R.restaurant_id, R.restaurant_name;

-- the top seller menu item
SELECT
    MI.item_name,
    MI.item_id,
    SUM(OI.quantity) AS total_quantity_sold
FROM Orders O
LEFT JOIN Order_Items OI
    ON O.order_id = OI.order_id
LEFT JOIN Menu_Items MI
    ON OI.item_id = MI.item_id
WHERE O.order_status = 'Delivered'
GROUP BY MI.item_name, MI.item_id
ORDER BY total_quantity_sold DESC;

-- total revenue for each order status
SELECT
    O.order_status,
    SUM(OI.quantity*OI.unit_price) AS total_revenue
FROM Orders O
LEFT JOIN Order_Items OI
    ON O.order_id = OI.order_id
GROUP BY O.order_status;
    
------------------------------------------------------------------
-- 5. ADDITIONAL DATA QUALITY CHECKS
------------------------------------------------------------------
-- unit price in Order_Items diff from the price in Menu_Items
SELECT 
    OI.order_id,
    OI.item_id,
    MI.item_name,
    OI.unit_price,
    MI.price,
    MI.price - OI.unit_price AS diff_between_prices
FROM Order_Items OI
LEFT JOIN Menu_Items MI
    ON OI.item_id = MI.item_id;
    
-- menu item msh mwgood fe restaurant
SELECT
    MI.item_id,
    MI.item_name
FROM Menu_Items MI
LEFT JOIN Restaurants R
    ON MI.restaurant_id = R.restaurant_id
WHERE R.restaurant_id IS NULL;

-- orders le customer id msh mwgood
SELECT
    O.order_id,
    C.customer_id
FROM Orders O
LEFT JOIN Customers C
    ON O.customer_id = C.customer_id
WHERE C.customer_id IS NULL;

------------------------------------------------------------------
-- 6. PIPELINE
------------------------------------------------------------------
-- DATA QUALITY VIEWS
-- orders mwgooda fe table ORDERS bs msh b-t-match 7aga fe table Order_Items
CREATE VIEW ORDERS_WITHOUT_ITEMS_VIEW AS
SELECT
    O.order_id 
FROM Orders O
LEFT JOIN Order_Items OI
    ON O.order_id = OI.order_id
WHERE OI.order_id IS NULL;

SELECT * FROM ORDERS_WITHOUT_ITEMS_VIEW;

INSERT INTO Orders
    (order_id, customer_id, order_status, delivery_location, delivery_contact_phone)
VALUES
    (3, 1, 'Pending', 'Cairo', '201030303030');
    
SELECT * FROM ORDERS_WITHOUT_ITEMS_VIEW;    
    
-- menu items never been ordered 
CREATE VIEW ITEMS_NOT_ORDERED_VIEW AS
SELECT 
    MI.item_id, 
    MI.item_name
FROM Menu_Items MI
LEFT JOIN Order_Items OI
    ON MI.item_id = OI.item_id
WHERE OI.item_id IS NULL;

SELECT * FROM ITEMS_NOT_ORDERED_VIEW;

INSERT INTO Menu_Items
    (item_id, restaurant_id, item_name, price)
VALUES
    (3, 1, 'potatos', 100);
    
SELECT * FROM ITEMS_NOT_ORDERED_VIEW;

-- menu items el quantity bt3tha msh s7
CREATE VIEW QUANTITY_VIEW AS
SELECT 
    OI.item_id,
    MI.item_name,
    OI.quantity
FROM Order_Items OI
LEFT JOIN Menu_Items MI
    ON OI.item_id = MI.item_id
WHERE OI.quantity <= 0;

SELECT * FROM QUANTITY_VIEW;

/*
-- intended test: expected error
INSERT INTO Order_Items
    (order_item_id, order_id, item_id, quantity, unit_price)
VALUES
    (4, 3, 3, 0, 100);
*/

-- diff el price while ordering w el menu price
CREATE VIEW DIFF_PRICES_VIEW AS
SELECT 
    OI.order_id,
    OI.item_id,
    MI.item_name,
    OI.unit_price,
    MI.price,
    MI.price - OI.unit_price AS diff_between_prices
FROM Order_Items OI
LEFT JOIN Menu_Items MI
    ON OI.item_id = MI.item_id
WHERE MI.price - OI.unit_price != 0; 
-- WHERE bytnfz abl el SELECT fa mynf3sh lw 3amlien alias fe SELECT nst5dmh fe WHERE

SELECT * FROM DIFF_PRICES_VIEW;

INSERT INTO Order_Items
    (order_item_id, order_id, item_id, quantity, unit_price)
VALUES
    (3, 3, 3, 1, 90);
    
SELECT * FROM DIFF_PRICES_VIEW;

-- PREPARATION VIEW
-- total price el items
CREATE VIEW ORDERS_VIEW AS
SELECT
    O.order_id,
    OI.item_id,
    MI.item_name,
    OI.quantity*OI.unit_price AS item_total
FROM Orders O
INNER JOIN Order_Items OI      -- INNER msh LEFT 3shan el LEFT kan hy-keep kol el delivered orders 7ata lw mafiesh fe el order items fa hykon NULL fe el output
    ON O.order_id = OI.order_id
INNER JOIN Menu_Items MI
    ON OI.item_id = MI.item_id
WHERE O.order_status = 'Delivered';

SELECT * FROM ORDERS_VIEW;

-- ANALYTICS USING VIEWS
SELECT 
    SUM(item_total) AS orders_revenue
FROM ORDERS_VIEW;

-- ORDER-LEVEL VIEWS
-- total each delivered order
CREATE VIEW DELIVERED_ORDER_TOTALS_VIEW AS
SELECT 
    O.order_id, 
    SUM(OI.quantity*OI.unit_price) AS order_total
FROM Orders O
LEFT JOIN Order_Items OI
    ON O.order_id = OI.order_id
WHERE O.order_status = 'Delivered'
GROUP BY O.order_id;

SELECT * FROM DELIVERED_ORDER_TOTALS_VIEW;

-- ANALYTICS USING VIEWS
SELECT AVG(order_total) AS avg_order_total
FROM DELIVERED_ORDER_TOTALS_VIEW;

-- UPDATABLE VIEWS
-- CREATE OR REPLACE VIEW: lw el VIEW mwgooda hy3mlha replace b-el t3rief el gdied w lw msh mwgoda hy3mlha
-- PRACTICE EXAMPLES TO UPDATE EXISTED VIEWS
CREATE OR REPLACE VIEW ITEMS_NOT_ORDERED_VIEW AS
SELECT 
    MI.item_id, 
    MI.item_name
FROM Menu_Items MI
LEFT JOIN Order_Items OI
    ON MI.item_id = OI.item_id
WHERE OI.item_id IS NULL;

SELECT * FROM ITEMS_NOT_ORDERED_VIEW;

CREATE OR REPLACE VIEW ORDERS_WITHOUT_ITEMS_VIEW AS
SELECT
    O.order_id 
FROM Orders O
LEFT JOIN Order_Items OI
    ON O.order_id = OI.order_id
WHERE OI.order_id IS NULL;

SELECT * FROM ORDERS_WITHOUT_ITEMS_VIEW;

------------------------------------------------------------------
-- 7. STAGING TABLE
------------------------------------------------------------------
-- An intermediate table that we use in the pipeline
-- bdl ma nd5l el row data direct fe table Customers msln, bn7tha fe temp table nzbtha w b3dien nn2l el mtzbt fe el main table

-- 1. CREATE THE STAGING TABLE
CREATE TABLE stg_customers (
    customer_id NUMBER,            -- didn't add constraints zy PRIMARY KEY w el kalam da 3shan e7na 3ayzien el row data ykon fieha mshakl w nktshfha b3dien
    first_name VARCHAR2(100),
    second_name VARCHAR2(100),
    phone_number VARCHAR2(12),
    email VARCHAR2(100),
    address VARCHAR2(200)
);

-- add row data fe el staging table
INSERT INTO stg_customers 
    (customer_id, first_name, second_name, phone_number, email, address)  
VALUES (
    3, ' Jamila Mohamed ', 'Ahmed', '201040404040', 'jamila@example.com', 'Cairo'
);

INSERT INTO stg_customers 
    (customer_id, first_name, second_name, phone_number, email, address)
VALUES (
    4, 'Malak', 'Ahmed', '201030303030', NULL, 'Giza'
);

INSERT INTO stg_customers 
    (customer_id, first_name, second_name, phone_number, email, address)
VALUES (
    5, 'Sara', 'Mohamed', '201020202020', 'sara@example.com', 'Giza'
);

INSERT INTO stg_customers 
    (customer_id, first_name, second_name, phone_number, email, address)
VALUES (
    5, 'Sara', 'Mohamed', '201050505050', 'sara@example.com', 'Mansoura'
);

-- 2. DATA CLEANING AND DEDUPLICATION
-- to discover any NULL value
SELECT * 
FROM stg_customers
WHERE customer_id IS NULL
OR first_name IS NULL
OR second_name IS NULL
OR phone_number IS NULL
OR email IS NULL
OR address IS NULL;

-- to discover the duplicate customers
SELECT 
    customer_id, 
    COUNT(*) AS customer_rows_cnt -- count all rows for each customer_id
FROM stg_customers
GROUP BY customer_id
HAVING COUNT(*) > 1;
/*
COUNT(*): count all the rows even when some columns have NULL values (ghalbn bnst5dmha lma bnkon 3ayzien kam row fe kol group)
COUNT(customer_id): count el values elli msh NULL fe el column
*/

-- zwdna el source updated column 3shan n7dd mien elli hn-keep it mn el duplicate customer rows
ALTER TABLE stg_customers
ADD source_updated_at TIMESTAMP;

-- hwa NULL delw2ty fa hn-add el value manual
UPDATE stg_customers
SET source_updated_at = TO_TIMESTAMP('2026-01-01 09:00:00', 'YYYY-MM-DD HH24:MI:SS')
WHERE phone_number = '201020202020';

UPDATE stg_customers
SET source_updated_at = TO_TIMESTAMP('2026-03-01 05:00:00', 'YYYY-MM-DD HH24:MI:SS')
WHERE phone_number = '201050505050';

SELECT customer_id, phone_number, source_updated_at 
FROM stg_customers;

-- CLEANING DATA
WITH cleaned_data AS (
    SELECT
        customer_id,
        TRIM(first_name) AS first_name,
        TRIM(second_name) AS second_name,
        phone_number,
        LOWER(TRIM(email)) AS email,
        address,
        ROW_NUMBER() OVER(
            PARTITION BY customer_id 
            ORDER BY source_updated_at DESC NULLS LAST -- NULLS LAST 3shan oracle mmkn y-add NULL values fe el awl m3 el DESC order
            ) AS rn
    FROM stg_customers
)
SELECT *
FROM cleaned_data
WHERE rn = 1
AND email IS NOT NULL
AND first_name IS NOT NULL
AND customer_id IS NOT NULL
AND phone_number IS NOT NULL
AND address IS NOT NULL;

-- 3. MERGE
-- MERGE the cleaned data into the main table
/* 
MERGE INTO ... USING () ON ()
WHEN MATCHED THEN UPDATE SET
WHEN NOT MATCHED THEN INSERT() VALUES();
*/
MERGE INTO Customers C
USING (
    -- code el cleaned data
    WITH cleaned_data AS (
    SELECT
        customer_id,
        TRIM(first_name) AS first_name,
        TRIM(second_name) AS second_name,
        phone_number,
        LOWER(TRIM(email)) AS email,
        address,
        -- ROW_NUMBER hna 3ala el source_updated_at 3shan ta5d a5r update bs mn el customer elli mtkrr mrtien
        ROW_NUMBER() OVER(
            PARTITION BY customer_id 
            ORDER BY source_updated_at DESC NULLS LAST -- NULLS LAST 3shan oracle mmkn y-add NULL values fe el awl m3 el DESC order
            ) AS rn
    FROM stg_customers
    )
    SELECT *
    FROM cleaned_data
    WHERE rn = 1
    AND email IS NOT NULL
    AND first_name IS NOT NULL
    AND customer_id IS NOT NULL
    AND phone_number IS NOT NULL
    AND address IS NOT NULL
) S
ON (C.customer_id = S.customer_id)

WHEN MATCHED THEN
    UPDATE SET
        C.first_name = S.first_name,
        C.second_name = S.second_name,
        C.phone_number = S.phone_number,
        C.email = S.email,
        C.address = S.address

WHEN NOT MATCHED THEN
    INSERT(
        customer_id,
        first_name,
        second_name,
        phone_number,
        email,
        address
    )
    
    VALUES(
        S.customer_id,
        S.first_name,
        S.second_name,
        S.phone_number,
        S.email,
        S.address
    );
    
SELECT *
FROM Customers
ORDER BY customer_id;

COMMIT;

------------------------------------------------------------------
-- 8. PIPELINE RUN LOG & FRESHNESS
------------------------------------------------------------------
-- da 3shan n3rf msln el pipeline esht8l emta? succeded wla failed? proceeded how many row? when did the last succeful run?
CREATE TABLE pipeline_run_log (
    run_id NUMBER GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
    pipeline_name VARCHAR2(100) NOT NULL,
    run_status VARCHAR2(20) NOT NULL,
    started_at TIMESTAMP NOT NULL,
    finished_at TIMESTAMP,
    rows_processed NUMBER DEFAULT 0,
    
    CONSTRAINT chk_run_status
        CHECK 
            (run_status IN('SUCCESS', 'RUNNING', 'FAILED'))
);

INSERT INTO pipeline_run_log
    (pipeline_name, run_status, started_at, finished_at, rows_processed)
VALUES(
    'food_delivery_pipeline', 
    'SUCCESS',
    SYSTIMESTAMP - INTERVAL '2' HOUR, -- el run bd2 mn 2 hours (INTERVAL: 3shan nmsl twkiet a previous run mn 8ir ma nktb date w time sabtien)
    SYSTIMESTAMP - INTERVAL '1' HOUR,
    2
);

COMMIT;

-- CALCULATE THE PIPELINE FRESHNESS (num of hours since the last successful run)
SELECT
    pipeline_name,
    MAX(finished_at) AS last_successful_run,
    ROUND(
        (CAST(SYSTIMESTAMP AS DATE) - 
        CAST(MAX(finished_at) AS DATE)) * 24, -- subtracting two dates in oracle returns the diff in days so here we *24 to return hours
        2
    ) AS hours_since_last_success
FROM pipeline_run_log
WHERE run_status = 'SUCCESS'
GROUP BY pipeline_name;

------------------------------------------------------------------
-- 9. FINAL ANALYTICS
------------------------------------------------------------------
-- revenue by month
SELECT
    TRUNC(O.order_timestamp, 'MM') AS revenue_month,
    SUM(OI.quantity * OI.unit_price) AS item_total
FROM Orders O
LEFT JOIN Order_Items OI
    ON O.order_id = OI.order_id
WHERE O.order_status = 'Delivered'
GROUP BY TRUNC(O.order_timestamp, 'MM');

-- top-selling menu items by revenue
SELECT
    MI.item_id,
    MI.item_name,
    SUM(OI.quantity * OI.unit_price) AS item_total
FROM Menu_Items MI
LEFT JOIN Order_Items OI
    ON MI.item_id = OI.item_id
LEFT JOIN Orders O
    ON OI.order_id = O.order_id
WHERE O.order_status = 'Delivered'
GROUP BY MI.item_id, MI.item_name
ORDER BY item_total DESC;



