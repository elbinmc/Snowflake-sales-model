-- 02_raw_sample_data.sql
-- Synthetic raw data. Dirty rows are intentional: duplicates, NULL email,
-- messy casing/whitespace, cancelled/returned orders, an unknown customer (999),
-- and a NULL customer_id. Amounts/dates land as text, like a real CSV export.

USE DATABASE SALES_PORTFOLIO;
USE SCHEMA RAW;

CREATE OR REPLACE TABLE raw_customers (
  customer_id NUMBER, customer_name VARCHAR, email VARCHAR, country VARCHAR
);
INSERT INTO raw_customers VALUES
  (1, 'Customer 1', 'customer1@example.com', 'US'),
  (2, 'Customer 2', 'customer2@example.com', 'AE'),
  (3, 'Customer 3', 'customer3@example.com', 'GB'),
  (4, 'Customer 4', 'customer4@example.com', 'IN'),
  (5, 'Customer 5', 'customer5@example.com', 'US'),
  (6, 'Customer 6', 'customer6@example.com', 'AE'),
  (7, 'Customer 7', 'customer7@example.com', 'GB'),
  (8, 'Customer 8', 'customer8@example.com', 'IN'),
  (9, 'Customer 9', 'customer9@example.com', 'US'),
  (10, 'Customer 10', 'customer10@example.com', 'AE'),
  (11, 'Customer 11', 'customer11@example.com', 'GB'),
  (12, 'Customer 12', 'customer12@example.com', 'IN'),
  (13, 'Customer 13', 'customer13@example.com', 'US'),
  (14, 'Customer 14', 'customer14@example.com', 'AE'),
  (15, 'Customer 15', 'customer15@example.com', 'GB'),
  (16, 'Customer 16', 'customer16@example.com', 'IN'),
  (17, 'Customer 17', 'customer17@example.com', 'US'),
  (18, 'Customer 18', 'customer18@example.com', 'AE'),
  (19, 'Customer 19', 'customer19@example.com', 'GB'),
  (20, 'Customer 20', 'customer20@example.com', 'IN'),
  (21, '  Priya Nair  ', NULL, 'in'),
  (2, 'Customer 2', 'customer2@example.com', 'US');

CREATE OR REPLACE TABLE raw_products (
  product_id NUMBER, product_name VARCHAR, category VARCHAR, unit_price VARCHAR
);
INSERT INTO raw_products VALUES
  (101, 'Wireless Headphones', 'Electronics', '2999'),
  (102, 'Mechanical Keyboard', 'Electronics', '4499'),
  (103, 'Cotton T-Shirt', 'Fashion', '799'),
  (104, 'Running Shoes', 'Fashion', '2499'),
  (105, 'Steel Water Bottle', 'Home', '599'),
  (106, 'Desk Lamp', 'Home', '1299'),
  (107, 'Yoga Mat', 'Fitness', '999'),
  (108, 'Dumbbell Set', 'Fitness', '1999'),
  (109, '  notebook pack ', 'Stationery', '349');

CREATE OR REPLACE TABLE raw_orders (
  order_id NUMBER, customer_id NUMBER, product_id NUMBER,
  order_date VARCHAR, quantity NUMBER, unit_price VARCHAR,
  total_amount VARCHAR, status VARCHAR
);
INSERT INTO raw_orders VALUES
  (1001, 4, 101, '2026-12-09', 1, '2999', '2999', 'COMPLETED'),
  (1002, 4, 102, '2026-12-14', 1, '4499', '4499', 'COMPLETED'),
  (1003, 7, 104, '2026-12-20', 1, '2499', '2499', 'COMPLETED'),
  (1004, 18, 107, '2026-10-15', 3, '999', '2997', 'COMPLETED'),
  (1005, 1, 103, '2026-12-14', 1, '799', '799', 'COMPLETED'),
  (1006, 7, 106, '2026-10-03', 2, '1299', '2598', 'COMPLETED'),
  (1007, 12, 105, '2026-10-24', 2, '599', '1198', 'COMPLETED'),
  (1008, 13, 102, '2026-12-10', 3, '4499', '13497', 'CANCELLED'),
  (1009, 12, 104, '2026-12-03', 1, '2499', '2499', 'COMPLETED'),
  (1010, 10, 102, '2026-10-28', 1, '4499', '4499', 'COMPLETED'),
  (1011, 15, 106, '2026-10-12', 1, '1299', '1299', 'COMPLETED'),
  (1012, 9, 102, '2026-12-21', 1, '4499', '4499', 'COMPLETED'),
  (1013, 8, 103, '2026-11-13', 1, '799', '799', 'RETURNED'),
  (1014, 18, 104, '2026-12-11', 1, '2499', '2499', 'COMPLETED'),
  (1015, 2, 106, '2026-11-09', 1, '1299', '1299', 'COMPLETED'),
  (1016, 19, 106, '2026-10-21', 2, '1299', '2598', 'COMPLETED'),
  (1017, 15, 103, '2026-11-05', 1, '799', '799', 'COMPLETED'),
  (1018, 18, 105, '2026-12-19', 2, '599', '1198', 'CANCELLED'),
  (1019, 13, 106, '2026-10-05', 3, '1299', '3897', 'COMPLETED'),
  (1020, 2, 102, '2026-10-21', 1, '4499', '4499', 'COMPLETED'),
  (1021, 14, 102, '2026-11-13', 3, '4499', '13497', 'RETURNED'),
  (1022, 17, 105, '2026-12-28', 1, '599', '599', 'COMPLETED'),
  (1023, 4, 105, '2026-12-11', 1, '599', '599', 'COMPLETED'),
  (1024, 6, 108, '2026-10-24', 1, '1999', '1999', 'RETURNED'),
  (1025, 6, 102, '2026-12-10', 3, '4499', '13497', 'COMPLETED'),
  (1026, 5, 106, '2026-10-18', 3, '1299', '3897', 'CANCELLED'),
  (1027, 20, 106, '2026-11-01', 1, '1299', '1299', 'CANCELLED'),
  (1028, 10, 104, '2026-10-08', 3, '2499', '7497', 'CANCELLED'),
  (1029, 3, 108, '2026-10-25', 3, '1999', '5997', 'COMPLETED'),
  (1030, 5, 108, '2026-12-06', 1, '1999', '1999', 'COMPLETED'),
  (1031, 20, 107, '2026-10-18', 1, '999', '999', 'COMPLETED'),
  (1032, 13, 106, '2026-11-17', 2, '1299', '2598', 'COMPLETED'),
  (1033, 8, 102, '2026-11-01', 3, '4499', '13497', 'COMPLETED'),
  (1034, 19, 104, '2026-10-03', 1, '2499', '2499', 'COMPLETED'),
  (1035, 2, 106, '2026-10-17', 1, '1299', '1299', 'COMPLETED'),
  (1036, 16, 104, '2026-12-05', 3, '2499', '7497', 'COMPLETED'),
  (1037, 8, 108, '2026-11-07', 1, '1999', '1999', 'COMPLETED'),
  (1038, 14, 106, '2026-11-14', 2, '1299', '2598', 'CANCELLED'),
  (1039, 2, 102, '2026-10-13', 1, '4499', '4499', 'COMPLETED'),
  (1040, 4, 104, '2026-10-07', 3, '2499', '7497', 'COMPLETED'),
  (1041, 14, 103, '2026-11-15', 1, '799', '799', 'CANCELLED'),
  (1042, 3, 108, '2026-12-04', 1, '1999', '1999', 'COMPLETED'),
  (1043, 18, 101, '2026-10-25', 1, '2999', '2999', 'COMPLETED'),
  (1044, 16, 108, '2026-10-28', 2, '1999', '3998', 'CANCELLED'),
  (1045, 6, 107, '2026-10-13', 1, '999', '999', 'CANCELLED'),
  (1046, 15, 105, '2026-11-23', 3, '599', '1797', 'COMPLETED'),
  (1047, 16, 103, '2026-10-10', 1, '799', '799', 'RETURNED'),
  (1048, 19, 101, '2026-12-11', 1, '2999', '2999', 'COMPLETED'),
  (1049, 16, 103, '2026-10-17', 1, '799', '799', 'CANCELLED'),
  (1050, 3, 102, '2026-12-28', 1, '4499', '4499', 'COMPLETED'),
  (1051, 19, 104, '2026-12-20', 1, '2499', '2499', 'COMPLETED'),
  (1052, 14, 106, '2026-11-07', 1, '1299', '1299', 'COMPLETED'),
  (1053, 13, 103, '2026-12-21', 1, '799', '799', 'COMPLETED'),
  (1054, 3, 101, '2026-11-20', 3, '2999', '8997', 'RETURNED'),
  (1055, 3, 104, '2026-12-09', 1, '2499', '2499', 'CANCELLED'),
  (1056, 3, 104, '2026-11-10', 1, '2499', '2499', 'COMPLETED'),
  (1057, 18, 105, '2026-12-26', 3, '599', '1797', 'COMPLETED'),
  (1058, 18, 105, '2026-12-04', 1, '599', '599', 'COMPLETED'),
  (1059, 4, 103, '2026-11-10', 3, '799', '2397', 'COMPLETED'),
  (1060, 11, 104, '2026-12-21', 1, '2499', '2499', 'COMPLETED'),
  (1001, 4, 101, '2026-12-09', 1, '2999', '2999', 'COMPLETED'),
  (1002, 4, 102, '2026-12-14', 1, '4499', '4499', 'COMPLETED'),
  (2001, NULL, 101, '2026-12-05', 1, '2999', '2999', ' completed '),
  (2002, 3, 103, '2026-12-06', 2, '799', '1598', 'Cancelled'),
  (2003, 999, 105, '2026-12-07', 1, '599', '599', 'COMPLETED');

-- Quick look at the mess:
SELECT COUNT(*) AS raw_order_rows FROM raw_orders;
SELECT status, COUNT(*) AS rows_per_status FROM raw_orders GROUP BY status ORDER BY 2 DESC;
