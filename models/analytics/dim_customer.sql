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
