# Sales Data Mart (Star Schema)

## Overview

The Sales Data Mart in the `gold` schema (SQL Server) has one fact table, `fact_sales`, and two dimensions, `dim_customers` and `dim_products`. All three are views built on the `silver` layer. It supports sales analysis by customer, product and date.

## Diagram

```mermaid
erDiagram
    dim_customers ||--o{ fact_sales : "customer_key"
    dim_products  ||--o{ fact_sales : "product_key"

    dim_customers {
        int customer_key PK
        int customer_id
        string customer_number
        string first_name
        string last_name
        string marital_status
        string gender
        date created_date
        date birthday
        string country
    }

    fact_sales {
        string order_number PK
        int customer_key FK
        int product_key FK
        date order_date
        date shipping_date
        date due_date
        int sales_amount
        int quantity
        int price
    }

    dim_products {
        int product_key PK
        int product_id
        string product_number
        string product_name
        string category_id
        string category_name
        string sub_category_name
        string maintenance
        int cost
        string product_line
        date start_date
    }
```

> Column names and data types follow the SQL in the repository (`scripts/gold` and `scripts/silver`).

## Fact view

### `fact_sales`

**Grain:** one row per sales detail record from the CRM source, expected to be one product per order (see [Notes](#notes)).

| Column | Key | Type | Description |
|---|---|---|---|
| `order_number` | PK | NVARCHAR | Sales order identifier |
| `customer_key` | FK | INT | References `dim_customers.customer_key` |
| `product_key` | FK | INT | References `dim_products.product_key` |
| `order_date` | | DATE | Date the order was placed |
| `shipping_date` | | DATE | Date the order was shipped |
| `due_date` | | DATE | Date the order is due |
| `sales_amount` | | INT | Line value: `quantity * price` |
| `quantity` | | INT | Units ordered |
| `price` | | INT | Price per unit |

## Dimension views

### `dim_customers`

| Column | Key | Type | Description |
|---|---|---|---|
| `customer_key` | PK | INT | Generated with `ROW_NUMBER()` ordered by `customer_id` |
| `customer_id` | | INT | Customer ID from the CRM source |
| `customer_number` | | NVARCHAR | Customer business code |
| `first_name` | | NVARCHAR | First name |
| `last_name` | | NVARCHAR | Last name |
| `marital_status` | | NVARCHAR | `Married`, `Single` or `n/a` |
| `gender` | | NVARCHAR | CRM value, falling back to ERP, else `n/a` |
| `created_date` | | DATE | Date the customer record was created |
| `birthday` | | DATE | Date of birth |
| `country` | | NVARCHAR | Country |

### `dim_products`

| Column | Key | Type | Description |
|---|---|---|---|
| `product_key` | PK | INT | Generated with `ROW_NUMBER()` ordered by `product_id` |
| `product_id` | | INT | Product ID from the CRM source |
| `product_number` | | NVARCHAR | Product business code |
| `product_name` | | NVARCHAR | Product name |
| `category_id` | | NVARCHAR | Category identifier |
| `category_name` | | NVARCHAR | Category |
| `sub_category_name` | | NVARCHAR | Subcategory |
| `maintenance` | | NVARCHAR | Maintenance attribute |
| `cost` | | INT | Current product cost (0 if missing in source) |
| `product_line` | | NVARCHAR | Product line |
| `start_date` | | DATE | Start date of the current product version |

## Relationships

| From | To | Cardinality |
|---|---|---|
| `dim_customers.customer_key` | `fact_sales.customer_key` | One to zero or many |
| `dim_products.product_key` | `fact_sales.product_key` | One to zero or many |

## Business rules

- `sales_amount = quantity * price`
- `dim_products` keeps only current products (`prd_end_date IS NULL`).
- Missing or inconsistent sales amounts are recalculated in the silver load.

## Sample queries

### Sales by country

```sql
SELECT c.country,
       SUM(f.sales_amount) AS total_sales,
       COUNT(DISTINCT f.order_number) AS orders
FROM gold.fact_sales f
JOIN gold.dim_customers c ON c.customer_key = f.customer_key
GROUP BY c.country
ORDER BY total_sales DESC;
```

### Sales and estimated margin by category

```sql
SELECT p.category_name,
       p.sub_category_name,
       SUM(f.sales_amount) AS total_sales,
       SUM(f.sales_amount - f.quantity * p.cost) AS estimated_margin
FROM gold.fact_sales f
JOIN gold.dim_products p ON p.product_key = f.product_key
GROUP BY p.category_name, p.sub_category_name
ORDER BY total_sales DESC;
```

### Data quality check for `sales_amount`

```sql
SELECT *
FROM gold.fact_sales
WHERE sales_amount IS NULL
   OR quantity IS NULL
   OR price IS NULL
   OR sales_amount <> quantity * price;
```

## Notes

- **Primary and foreign keys** are logical. Views do not enforce them.
- **Fact grain:** `order_number` repeats if an order has several products, so it is not unique on its own. Use (`order_number`, `product_key`) and verify it against the data.
- **Surrogate keys** are generated at query time, so they can change when the underlying data changes.
- **Margin** uses the current cost, so it is approximate for older sales.
- **No date dimension** exists. Adding `dim_date` would help with fiscal periods and holidays.
