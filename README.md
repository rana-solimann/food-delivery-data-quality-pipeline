# Food Delivery Data Analytics & Data Quality Pipeline

A SQL-based project built using Oracle SQL to analyze food delivery orders, explore restaurant and menu item performance, and practice data quality checks and pipeline concepts.

## Project Overview

This project simulates a food delivery database and uses SQL to turn order data into business insights.

It covers two main areas:

- **Data Analytics:** Analyzing order status, delivered revenue, customer activity, restaurant performance, and menu item sales.
- **Data Quality & Pipeline Concepts:** Identifying data issues, enforcing database constraints, creating data quality views, cleaning staging data, handling duplicates, and loading valid records into the main table.

## Technologies Used

- Oracle SQL
- Oracle SQL Developer

## Database Schema

The database contains five main tables:

| Table | Description |
|---|---|
| `Customers` | Stores customer information |
| `Restaurants` | Stores restaurant details and status |
| `Menu_Items` | Stores menu items, their restaurants, and prices |
| `Orders` | Stores customer orders and delivery information |
| `Order_Items` | Stores the items included in each order, their quantities, and order-time prices |

Primary keys, foreign keys, unique constraints, `NOT NULL` constraints, and check constraints are used to maintain data integrity.

## Project Workflow

### 1. Database Creation & Sample Data

- Created the database tables and inserted sample data.
- Practiced basic SQL operations, including `SELECT`, `INSERT`, `UPDATE`, and `DELETE`.
- Added relationships between customers, orders, restaurants, menu items, and order items.

### 2. Data Quality Checks

Created queries and views to identify potential data issues, including:

- Orders without items.
- Menu items that have never been ordered.
- Invalid quantities.
- Orders referencing missing customers.
- Menu items referencing missing restaurants.
- Differences between the menu price and the price recorded when an item was ordered.

### 3. Data Analytics

Used SQL queries to analyze:

- Order counts by status.
- Delivered order revenue.
- Revenue and order counts by restaurant.
- Customer order activity and revenue.
- Average delivered order value.
- Top-selling menu items by quantity and revenue.
- Revenue by order status and month.

**Business Rule:** Revenue analytics focus on orders with `Delivered` status, unless a query explicitly analyzes revenue by status.

### 4. Views

Created views to organize reusable data quality and analytics logic, including:

- `ORDERS_WITHOUT_ITEMS_VIEW`
- `ITEMS_NOT_ORDERED_VIEW`
- `QUANTITY_VIEW`
- `DIFF_PRICES_VIEW`
- `ORDERS_VIEW`
- `DELIVERED_ORDER_TOTALS_VIEW`

Also practiced modifying existing views using `CREATE OR REPLACE VIEW`.

### 5. Staging Data & Cleaning

Created a staging table to simulate incoming customer data before loading it into the main `Customers` table.

The cleaning process includes:

- Removing extra spaces using `TRIM()`.
- Standardizing email values using `LOWER()`.
- Identifying records with missing required values.
- Detecting duplicate customer records.
- Using `ROW_NUMBER()` and `source_updated_at` to select the latest record for each customer.

### 6. Loading Clean Data

Used the SQL `MERGE` statement to insert or update valid, cleaned customer records in the main table.

This demonstrates a basic SQL-based ETL workflow:

**Staging → Cleaning & Deduplication → Merge into Customers**

### 7. Pipeline Run Log & Freshness

Created a `pipeline_run_log` table to practice tracking pipeline execution details, including:

- Pipeline name and run status.
- Start and finish timestamps.
- Number of processed rows.

A freshness query calculates the number of hours since the latest successful run.

The project uses sample run-log data; it does not implement an automated scheduler.

## Sample Business Insights

Based on the sample dataset:

| Metric | Result |
|---|---:|
| Delivered revenue | 400 |
| Revenue from fried chicken | 400 |

The sample data contains one delivered order, with two units of fried chicken recorded at an order-time unit price of 200.

## Screenshots

### Data Cleaning
![Cleaned Data](screenshots/cleaned_data.png)

### Pipeline Freshness
![Pipeline Freshness](screenshots/pipeline_freshness.png)

### Revenue by Month
![Revenue by Month](screenshots/revenue%20by%20month.png)

### Top-Selling Item by Revenue
![Top-Selling Item by Revenue](screenshots/top-selling_item_by_revenue.png)
## How to Run

1. Open Oracle SQL Developer and connect to an Oracle database.
2. Open the SQL script in the project.
3. Execute the script sections in order.
4. Review the query results and data quality checks.

**Note:** The script creates database objects and inserts sample data. Running it again in the same schema may produce errors if the tables, views, constraints, or records already exist. Use a fresh schema or reset the existing objects before rerunning the full script.

## Project Scope & Limitations

- The project uses a small, simulated food delivery dataset.
- The pipeline is demonstrated through SQL statements and sample run-log data; it is not an automated production pipeline.
- Pipeline freshness is based on the recorded successful run timestamp.
- Business insights reflect only the sample data included in the project.

## Future Improvements

- Add more sample data and advanced data quality rules.
- Automate pipeline execution and scheduling.
- Connect the database to a dashboarding tool.
- Add automated pipeline monitoring and alerting.
