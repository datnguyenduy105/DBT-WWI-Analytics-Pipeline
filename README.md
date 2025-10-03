# DBT Project with Wide World Importers Dataset

This project builds a robust data pipeline using **DBT** and **BigQuery** to transform and analyze the **Wide World Importers** dataset. It focuses on creating staging and analytical models, ensuring data quality with comprehensive tests, and preparing for future automation.

---

## 🎯 1. Project Overview

- **Dataset**: Wide World Importers (focusing on sales, orders, products, persons, and regions).
- **Tools**: DBT (Data Build Tool), BigQuery.
- **Objectives**:
  - Build staging and analytical models for a data warehouse.
  - Ensure data quality through tests (not null, unique, foreign key, accepted values).
  - Handle NULL values intelligently (distinguishing between source NULLs and missing data).
  - Plan for pipeline automation with scheduling tools (e.g., Airflow in future).

---

## 🏗️ 2. Architecture

- **Source Data**: Wide World Importers dataset stored in BigQuery.
- **Staging Layer**: Standardized tables (e.g., `stg_fact_sales_orders`, `stg_dim_person`).
- **Analytical Layer**: Dimension and fact tables (e.g., `dim_customer`, `fact_sales_order_line`).
- **Testing Layer**: DBT tests for data quality validation.
![alt text](architecture.jpg)
*Figure 1: High-level Architecture Diagram*

| **Component** | **Description** | **Tool** |
| --- | --- | --- |
| Source Data | Wide World Importers dataset in BigQuery | BigQuery |
| Staging Layer | Standardizes raw data, casts data types, adds default values | DBT |
| Analytical Layer | Builds dimension and fact tables, joins data, computes metrics | DBT |
| Testing Layer | Ensures data quality: not null, unique, foreign key, accepted values | DBT |

---

## 📊 3. Dataset Introduction

### About the Dataset

The **Wide World Importers** dataset, created by Microsoft, simulates a wholesale company's operations, including sales, purchasing, and inventory data. This project focuses on the following domains:

- **Sales & Orders**: Customer transactions and order details.
- **Products**: Product details, suppliers, and packaging types.
- **Persons**: Employees, salespeople, and contacts.
- **Regions**: Cities and state/provinces for delivery and postal addresses.

The dataset is stored in BigQuery under the schema `vit-lam-data.wide_world_importers.`. For more details, refer to the official documentation: [WideWorldImporters Documentation](https://dataedo.com/samples/html/WideWorldImporters/doc/WideWorldImporters_5/home.html).

### 🔑 Schema of Key Tables

| **Table** | **Description** | **Key Columns** |
| --- | --- | --- |
| `sales__orders` | Stores sales order headers | `order_id`, `customer_id`, `salesperson_person_id`, `order_date`, `expected_delivery_date`, `is_undersupply_backordered` |
| `sales__order_lines` | Stores line items of sales orders | `order_line_id`, `order_id`, `stock_item_id`, `package_type_id`, `quantity`, `unit_price` |
| `sales__customers` | Stores customer information | `customer_id`, `customer_name`, `buying_group_id`, `customer_category_id`, `delivery_city_id`, `primary_contact_person_id` |
| `sales__customer_categories` | Stores customer category details | `customer_category_id`, `customer_category_name` |
| `sales__buying_groups` | Stores buying group details | `buying_group_id`, `buying_group_name` |
| `purchasing__suppliers` | Stores supplier information | `supplier_id`, `supplier_name`, `supplier_category_id` |
| `purchasing__supplier_categories` | Stores supplier category details | `supplier_category_id`, `supplier_category_name` |
| `application__people` | Stores person details (employees, contacts) | `person_id`, `full_name`, `search_name`, `is_employee`, `is_salesperson` |
| `application__state_provinces` | Stores state/province details | `state_province_id`, `state_province_name` |
| `warehouse__package_types` | Stores package type details | `package_type_id`, `package_type_name` |

---

## ⚙️ 4. Project Workflow

This section outlines the project structure, data modeling, testing, and manual execution processes.

### 📁 4.1. Project Structure

- **/staging**: Staging tables (e.g., `stg_fact_sales_orders`, `stg_dim_person`).
- **/analytics**: Dimension and fact tables (e.g., `dim_customer`, `fact_sales_order_line`).
- **/tests**: Data quality tests.

**Directory Structure**

```
/dbt_project
  /staging
    - stg_fact_sales_orders.sql
    - stg_dim_customer_category.sql
    - stg_dim_customer_category.sql
    - ...
  /analytics
    - dim_customer.sql
    - dim_product.sql
    - fact_sales_order_line.sql
    - ...
  /tests
    - dim_customer.yml
    - dim_product.yml
    - ...
```

### 📝 4.2. Building Staging Tables

Staging tables standardize raw data by casting data types and adding default values. Example:

```sql
-- staging/stg_fact_sales_orders.sql
SELECT
    CAST(order_id AS INTEGER) AS sales_order_key
    , CAST(is_undersupply_backordered AS BOOLEAN) AS is_undersupply_backordered_boolean
    , CAST(backorder_order_id AS INTEGER) AS backorder_order_key
    , CAST(customer_purchase_order_number AS STRING) AS customer_purchase_order_key
    , CAST(customer_id AS INTEGER) AS customer_key
    , CAST(picked_by_person_id AS INTEGER) AS picked_by_person_key
    , CAST(salesperson_person_id AS INTEGER) AS salesperson_person_key
    , CAST(contact_person_id AS INTEGER) AS contact_person_key
    , CAST(order_date AS DATE) AS order_date
    , CAST(expected_delivery_date AS DATE) AS expected_delivery_date
    , CAST(picking_completed_when AS DATETIME) AS order_picking_completed_when
  FROM stg_fact_sales_order__source
```

**Table of Staging Tables Created:**

| **Table** | **Description** | **Source Table** |
| --- | --- | --- |
| `stg_fact_sales_orders` | Standardizes sales order data | `sales__orders`  |
| `stg_dim_person` | Standardizes person data | `application__people`  |
| `stg_dim_customer_category` | Standardizes customer categories | `sales__customer_categories` |
| `stg_dim_buying_group` | Standardizes buying groups (adds "Undefined") | `sales__buying_groups` |
| ... | ... | ... |

### 🧮 4.3. Building Analytical Models

#### 4.3.1. Diagrams

You can find the diagrams at [`diagrams`](diagrams).

![alt text](diagrams/sales_order_model.png)
*Figure 2: DBT Model *

#### 4.3.2. Example Dimension Table: `dim_customer`

```sql
-- analytics/dim_customer.sql
WITH dim_customer__source AS (
  SELECT 
    *
  FROM `vit-lam-data.wide_world_importers.sales__customers`
)

, dim_customer__rename_column AS (
  SELECT
    customer_id AS customer_key
    , customer_name
    , is_statement_sent AS is_statement_sent_boolean
    , is_on_credit_hold AS is_on_credit_hold_boolean
    , payment_days
    , credit_limit
    , standard_discount_percentage
    , bill_to_customer_id AS bill_to_customer_key 
    , customer_category_id AS customer_category_key
    , buying_group_id AS buying_group_key
    , primary_contact_person_id AS primary_contact_person_key
    , alternate_contact_person_id AS alternate_contact_person_key
    , delivery_method_id AS delivery_method_key
    , delivery_city_id AS delivery_city_key
    , account_opened_date
  FROM dim_customer__source
)

, dim_customer__cast_type AS (
  SELECT
    CAST(customer_key AS INTEGER) AS customer_key
    , CAST(customer_name AS STRING) AS customer_name
    , CAST(is_statement_sent_boolean AS BOOLEAN) AS is_statement_sent_boolean
    , CAST(is_on_credit_hold_boolean AS BOOLEAN) AS is_on_credit_hold_boolean
    , CAST(payment_days AS INTEGER) AS payment_days
    , CAST(credit_limit AS NUMERIC) AS credit_limit
    , CAST(standard_discount_percentage AS NUMERIC) AS standard_discount_percentage
    , CAST(bill_to_customer_key AS INTEGER) AS bill_to_customer_key
    , CAST(customer_category_key AS INTEGER) AS customer_category_key
    , CAST(buying_group_key AS INTEGER) AS buying_group_key
    , CAST(primary_contact_person_key AS INTEGER) AS primary_contact_person_key
    , CAST(alternate_contact_person_key AS INTEGER) AS alternate_contact_person_key
    , CAST(delivery_method_key AS INTEGER) AS delivery_method_key
    , CAST(delivery_city_key AS INTEGER) AS delivery_city_key
    , CAST(account_opened_date AS DATE) AS account_opened_date
  FROM dim_customer__rename_column
)

, dim_customer__convert_boolean AS (
  SELECT 
    *
    , CASE 
    WHEN is_statement_sent_boolean = TRUE THEN 'Sent Statement'
    WHEN is_statement_sent_boolean = FALSE THEN 'Not Sent Statement'
    WHEN is_statement_sent_boolean IS NULL THEN 'Undefined'
    ELSE 'Invalid'
    END AS is_statement_sent
    , CASE 
        WHEN is_on_credit_hold_boolean = TRUE THEN 'On Creadit Hold'
        WHEN is_on_credit_hold_boolean = FALSE THEN 'Not On Credit Hold'
        WHEN is_on_credit_hold_boolean IS NULL THEN 'Undefined'
        ELSE 'Invalid'
      END AS is_on_credit_hold
  FROM dim_customer__cast_type
)

, dim_customer__handle_null AS (
  SELECT
    customer_key
    , customer_name
    , is_statement_sent
    , is_on_credit_hold
    , payment_days
    , credit_limit
    , standard_discount_percentage
    , IFNULL(bill_to_customer_key, 0) AS bill_to_customer_key
    , IFNULL(customer_category_key, 0) AS customer_category_key
    , IFNULL(buying_group_key, 0) AS buying_group_key
    , IFNULL(primary_contact_person_key, 0) AS primary_contact_person_key
    , IFNULL(alternate_contact_person_key, 0) AS alternate_contact_person_key
    , IFNULL(delivery_method_key, 0) AS delivery_method_key
    , IFNULL(delivery_city_key, 0) AS delivery_city_key
    , account_opened_date
  FROM dim_customer__convert_boolean
)

, dim_customer__add_undefined_record AS (
  SELECT
    customer_key
    , customer_name
    , is_statement_sent
    , is_on_credit_hold
    , payment_days
    , credit_limit
    , standard_discount_percentage
    , bill_to_customer_key
    , customer_category_key
    , buying_group_key
    , primary_contact_person_key
    , alternate_contact_person_key
    , delivery_method_key
    , delivery_city_key
    , account_opened_date
  FROM dim_customer__handle_null

  UNION ALL
  SELECT
    0 AS customer_key
    , 'Undefined' AS customer_name
    , 'Undefined' AS is_statement_sent
    , 'Undefined' AS is_on_credit_hold
    , NULL AS payment_days
    , NULL AS credit_limit
    , NULL AS standard_discount_percentage
    , 0 AS bill_to_customer_key
    , 0 AS customer_category_key
    , 0 AS buying_group_key
    , 0 AS primary_contact_person_key
    , 0 AS alternate_contact_person_key
    , 0 AS delivery_method_key
    , 0 AS delivery_city
    , NULL AS account_opened_date


  UNION ALL
  SELECT
    -1 AS customer_key
    , 'Invalid' AS customer_name
    , 'Invalid' AS is_statement_sent
    , 'Invalid' AS is_on_credit_hold
    , NULL AS payment_days
    , NULL AS credit_limit
    , NULL AS standard_discount_percentage
    , -1 AS bill_to_customer_key
    , -1 AS customer_category_key
    , -1 AS buying_group_key
    , -1 AS primary_contact_person_key
    , -1 AS alternate_contact_person_key
    , -1 AS delivery_method_key
    , -1 AS delivery_city
    , NULL AS account_opened_date
)


SELECT
  dim_customer.customer_key
  , dim_customer.customer_name
  , dim_customer.is_statement_sent
  , dim_customer.is_on_credit_hold
  , dim_customer.payment_days
  , dim_customer.credit_limit
  , dim_customer.standard_discount_percentage
  , dim_customer.bill_to_customer_key
  -- LEFT JOIN bang nao thi nho them IFNULL/COALESCE cho cac cot cua bang do de tranh NULL
  , IFNULL(dim_customer_bill_to.customer_name, 'Invalid') AS bill_to_customer_name
  , dim_customer.customer_category_key
  , IFNULL(dim_customer_category.customer_category_name, 'Invalid') AS customer_category_name
  , dim_customer.buying_group_key
  , IFNULL(dim_buying_group.buying_group_name, 'Invalid') AS buying_group_name
  , dim_customer.primary_contact_person_key
  , IFNULL(dim_person_primary.full_name, 'Invalid') AS primary_contact_full_name
  , dim_customer.alternate_contact_person_key
  , IFNULL(dim_person_alternate.full_name, 'Invalid') AS alternate_contact_full_name
  , dim_customer.delivery_method_key
  , IFNULL(dim_delivery_method.delivery_method_name, 'Invalid') AS delivery_method_name
  , dim_customer.delivery_city_key
  , IFNULL(dim_city_delivery.city_name, 'Invalid') AS delivery_city_name
  , IFNULL(dim_city_delivery.state_province_key, -1) AS delivery_state_province_key
  , IFNULL(dim_city_delivery.state_province_name, 'Invalid') AS delivery_state_province_name
  , IFNULL(dim_city_delivery.sales_territory, 'Invalid') AS delivery_sales_territory
  , IFNULL(dim_city_delivery.country_key, -1) AS delivery_country_key
  , IFNULL(dim_city_delivery.country_name, 'Invalid') AS delivery_country_name
  , IFNULL(dim_city_delivery.country_type, 'Invalid') AS delivery_country_type
  , IFNULL(dim_city_delivery.continent_name, 'Invalid') AS delivery_continent_name
  , IFNULL(dim_city_delivery.region_name, 'Invalid') AS delivery_region_name
  , IFNULL(dim_city_delivery.subregion_name, 'Invalid') AS delivery_subregion_name
  , dim_customer.account_opened_date
FROM dim_customer__add_undefined_record AS dim_customer

LEFT JOIN dim_customer__add_undefined_record AS dim_customer_bill_to
  ON dim_customer.bill_to_customer_key = dim_customer_bill_to.customer_key

LEFT JOIN {{ ref('stg_dim_customer_category')}} AS dim_customer_category
  ON dim_customer.customer_category_key = dim_customer_category.customer_category_key

LEFT JOIN {{ ref('stg_dim_buying_group')}} AS dim_buying_group
  ON dim_customer.buying_group_key = dim_buying_group.buying_group_key

LEFT JOIN {{ ref('dim_person') }} AS dim_person_primary
  ON dim_customer.primary_contact_person_key = dim_person_primary.person_key

LEFT JOIN {{ ref('dim_person') }} AS dim_person_alternate
  ON dim_customer.alternate_contact_person_key = dim_person_alternate.person_key

LEFT JOIN {{ ref('dim_delivery_method') }} AS dim_delivery_method
  ON dim_customer.delivery_method_key = dim_delivery_method.delivery_method_key

LEFT JOIN {{ ref('dim_city') }} AS dim_city_delivery
  ON dim_customer.delivery_city_key = dim_city_delivery.city_key

LEFT JOIN {{ ref('dim_customer_membership') }} AS dim_membership
  ON dim_customer.customer_key = dim_membership.customer_key
```
### 4.3.3. Example Fact Table: `fact_sales_order_line`

```sql
-- analytics/fact_sales_order_line.sql

WITH fact_sales_order_line__source AS (
  SELECT *
  FROM `vit-lam-data.wide_world_importers.sales__order_lines`
)


, fact_sales_order_line__rename_recast AS (
  SELECT
    CAST(order_line_id AS INTEGER) AS sales_order_line_key
    , CAST(order_id AS INTEGER) AS sales_order_key
    , CAST(stock_item_id AS INTEGER) AS product_key
    , CAST(package_type_id AS INTEGER) AS package_type_key
    , CAST(description AS STRING) AS description
    , CAST(quantity AS INTEGER) AS quantity
    , CAST(unit_price AS NUMERIC) AS unit_price
    , CAST(tax_rate AS NUMERIC) AS tax_rate
    , CAST(picking_completed_when AS DATE) AS picking_completed_when  
  FROM fact_sales_order_line__source
)

, fact_sales_order_line__handle_null AS (
  SELECT
    sales_order_line_key
    , IFNULL(sales_order_key, 0) AS sales_order_key
    , IFNULL(product_key, 0) AS product_key
    , IFNULL(package_type_key, 0) AS package_type_key
    , IFNULL(description, 'Undefined') AS description
    , quantity
    , unit_price
    , tax_rate
    , picking_completed_when
  FROM fact_sales_order_line__rename_recast
)

, fact_sales_order_line__calculate_measure AS(
  SELECT
    sales_order_line_key
    , sales_order_key
    , product_key
    , package_type_key
    , description
    , quantity
    , unit_price
    , tax_rate
    , quantity * unit_price AS gross_amount
    , unit_price * quantity * tax_rate / 100 AS tax_amount
    , (quantity * unit_price) - (unit_price * quantity * tax_rate / 100) AS net_amount 
    , picking_completed_when
  FROM fact_sales_order_line__handle_null
)

SELECT DISTINCT
  fact_order_line.sales_order_line_key 
  , fact_order_line.sales_order_key
  , FARM_FINGERPRINT(
    CONCAT(
      COALESCE(fact_order.is_undersupply_backordered, 'Invalid')
      , ','
      , fact_order_line.package_type_key
  )) AS sales_order_line_indicator_key 
  , fact_order_line.product_key

  , COALESCE(fact_order.backorder_order_key, -1) AS backorder_order_key
  , COALESCE(fact_order.customer_key, -1) AS customer_key
  , COALESCE(fact_order.picked_by_person_key, -1) AS picked_by_person_key
  , COALESCE(fact_order.salesperson_person_key, -1) AS salesperson_person_key
  , COALESCE(fact_order.contact_person_key, -1) AS contact_person_key
  , COALESCE(fact_order.customer_purchase_order_key, 'Invalid') AS customer_purchase_order_key

  , fact_order_line.description
  , fact_order_line.quantity
  , fact_order_line.unit_price
  , fact_order_line.tax_rate
  , fact_order_line.gross_amount
  , fact_order_line.tax_amount
  , fact_order_line.net_amount
  , fact_order.order_date
  , fact_order.expected_delivery_date
  , fact_order_line.picking_completed_when
  , fact_order.order_picking_completed_when
FROM fact_sales_order_line__calculate_measure AS fact_order_line
LEFT JOIN {{ref('stg_fact_sales_order_line')}} AS fact_order
  ON fact_order_line.sales_order_key = fact_order.sales_order_key
LEFT JOIN {{ref('dim_customer')}} AS dim_customer
  ON fact_order.customer_key = dim_customer.customer_key
LEFT JOIN {{ref('dim_customer_membership')}} AS dim_membership
  ON dim_customer.customer_key = dim_membership.customer_key
  AND fact_order.order_date BETWEEN dim_membership.begin_effective_date AND dim_membership.end_effective_date
```
### 4.3.4. Key Model Examples

| Table | Type | Description | Dependencies |
| --- | --- | --- | --- |
| **dim_customer** | Dimension | Customer info (with buying group / contact persons / locations) | stg_dim_customer_category, stg_dim_buying_group, dim_city, dim_person, dim_delivery_method, dim_customer_membership |
| **dim_product** | Dimension | Product info (includes brand / supplier details) | dim_supplier, stg_dim_color, dim_package_type, stg_dim_external_product, |
| **dim_supplier** | Dimension | Supplier info with category details, dim_category | stg_dim_supplier_category |
| **dim_person** | Dimension | Person info (employees / salespeople / contacts) | - |
| **dim_package_type** | Dimension | Types of packages including 'Undefined' & 'Invalid' | - |
| **dim_sales_order_line_indicator** | Dimension | Indicators based on backorder status & package type | dim_package_type |
| **dim_date** | Dimension | Date dimension with calendar breakdown | - |
| **dim_state_province** | Dimension | State/Province details | - |
| **fact_sales_order_line** | Fact | Order line details with customer/product/person info | stg_fact_sales_orders, dim_customer, dim_product, dim_person, dim_package_type, dim_date |
| **stg_dim_supplier_category** | Staging | Supplier category lookup | vit-lam-data.wide_world_importers.purchasing__supplier_categories |
| **stg_dim_customer_category** | Staging | Customer category lookup | vit-lam-data.wide_world_importers.sales__customer_categories |
| **stg_dim_buying_group** | Staging | Buying group info (with fallback) | vit-lam-data.wide_world_importers.sales__buying_groups |

### **🧪 4.4. Data Quality Testing**

Comprehensive tests ensure data reliability. Example for `dim_customer`:

```yaml
version 2:

models:
  - name: dim_customer
    columns:
      - name: customer_key
        tests:
          - not_null
          - unique

      - name: customer_name
        tests:
          - not_null

      - name: is_statement_sent
        tests:
          - not_null
          - accepted_values:
              values: ['Not Sent Statement', 'Undefined', 'Invalid']

      - name: is_on_credit_hold
        tests:
          - not_null
          - accepted_values:
              values: ['Not On Credit Hold', 'Undefined', 'Invalid']

      - name: bill_to_customer_key
        tests:
          - not_null

      - name: bill_to_customer_name
        tests:
          - not_null  

      - name: customer_category_key
        tests:
          - not_null
          - relationships:
              to: ref('stg_dim_customer_category')
              field: customer_category_key

      - name: customer_category_name
        tests:
          - not_null  

      - name: buying_group_key
        tests: 
          - not_null
          - relationships:
              to: ref('stg_buying_group')     
              field: buying_group_key

      - name: buying_group_name
        tests:
          - not_null    

      - name: primary_contact_person_key
        tests:
          - not_null
          - relationships:
              to: ref('dim_person')     
              field: person_key

      - name: primary_contact_full_name
        tests:
          - not_null  

      - name: alternate_contact_person_key
        tests:
          - relationships:
              to: ref('dim_person')     
              field: person_key

      - name: alternate_contact_full_name
        tests:
          - not_null    

      - name: delivery_method_key
        tests:
          - not_null
          - relationships:
              to: ref('dim_delivery_method')     
              field: delivery_method_key  

      - name: delivery_method_name
        tests:
          - not_null    

      - name: delivery_city_key
        tests:
          - not_null
          - relationships:
              to: ref('dim_city')     
              field: city_key

      - name: delivery_city_name
        tests:    
          - not_null    

      - name: delivery_state_province_key
        tests:
          - not_null

      - name: delivery_state_province_name
        tests:
          - not_null

      - name: delivery_sales_territory
        tests:
          - not_null

      - name: delivery_country_key
        tests:
          - not_null  

      - name: delivery_country_name       
        tests:
          - not_null  

      - name: delivery_country_type
        tests:
          - not_null  

      - name: delivery_continent_name           
        tests:
          - not_null  

      - name: delivery_region_name    
        tests:
          - not_null  

      - name: delivery_subregion_name   
        tests:
          - not_null  
```

**Table of Test Types Applied:**

| **Test Type** | **Example** | **Purpose** |
| --- | --- | --- |
| not_null | `customer_key` in dim_customer | Ensures no NULL values |
| unique | `sales_order_line_key` in fact_sales_order_line | Ensures no duplicates |
| relationships | `customer_key` joins with `dim_customer` | Validates foreign key integrity |
| accepted_values | `is_statement_sent` ("Sent", "Not Sent") | Ensures valid values |
| accepted_range | `order_date` from 2013 to current | Ensures dates are in valid range |
| expression_is_true | `gross_amount = unit_price * quantity`  | Validates computed fields |
| equal_rowcount | Compare `row counts` between fact and source | Ensures no data loss |
| custom_test_equal_sum | Compare `quantity` sum between fact and source | Ensures aggregated values match |

### **⚠️ 4.5. Handling NULL Values**

NULL values are handled by distinguishing two types:

- **NULL from Source Data**: For example, `buying_group_id` in `sales__customers` can be NULL. I used `COALESCE(buying_group_id, 0)` and joined with `stg_dim_buying_group` (which includes a default "Undefined" for key 0).
- **NULL from Missing Data**: If `primary_contact_person_key` doesn’t join with `dim_person`, I kept it NULL and added a not_null test to catch the issue.