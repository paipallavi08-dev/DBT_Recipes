{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}
{% set platforms = [
    'adform',
    'adglow',
    'adjust',
    'amazon_dsp',
    'apple_search_ads',
    'criteo',
    'facebook_ads',
    'flashtalking',
    'gemius',
    'google_ads',
    'google_ads_youtube',
    'google_sa360',
    'google_cm360',
    'google_dv360',
    'google_dv360_youtube',
    'line_ads',
    'linkedin',
    'microsoft_ads',
    'pinterest',
    'reddit',
    'site_serve',
    'sklik',
    'snapchat',
    'teads',
    'tiktok',
    'ttd',
    'twitter_ads',
    'xandr'
] %}
{% set enabled_packages = get_enabled_packages(platforms) %}
{% set is_enabled = check_any_platform_enabled(platforms) %}

/*
google_ads_table and microsoft_ads_table variables are used in the sa360 cte
to avoid any compilation error while using ref() within a conditional block
in sa360_site_exclusions macro
*/

{% if var('include_google_ads', false) %}
    {% set google_ads_table = ref('dim_google_ads__media_buy') %}
{% else %}
    {% set google_ads_table = none %}
{% endif %}

{% if var('include_microsoft_ads', false) %}
    {% set microsoft_ads_table = ref('dim_microsoft_ads__media_buy') %}
{% else %}
    {% set microsoft_ads_table = none %}
{% endif %}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "multi_platform"] + platforms,
        enabled = is_enabled
    )
}}

WITH

{% if var('include_google_ads', false) %}
    google_ads AS (

        SELECT

            '1' AS granularity,
            -- Media Buys
            media_buy_id,
            media_buy_name,
            media_buy_name_harmonised,
            CAST(NULL AS STRING) AS media_buy_status,
            CAST(NULL AS DATE) AS media_buy_start_date,
            CAST(NULL AS DATE) AS media_buy_end_date,
            media_buy_type,
            CAST(NULL AS STRING) AS media_buy_format,
            CAST(NULL AS STRING) AS media_buy_section,
            CAST(NULL AS STRING) AS media_buy_goal_value,
            CAST(NULL AS STRING) AS media_buy_cost_model,
            CAST(NULL AS STRING) AS media_buy_external_id,
            CAST(NULL AS STRING) AS media_buy_targeting_type,
            CAST(NULL AS STRING) AS media_buy_targeting_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_min_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_max_age,
            CAST(NULL AS STRING) AS media_buy_targeting_interests,
            CAST(NULL AS STRING) AS media_buy_targeting_gender,
            CAST(NULL AS STRING) AS media_buy_targeting_location,
            CAST(NULL AS STRING) AS media_buy_targeting_country,
            CAST(NULL AS STRING) AS media_buy_targeting_country_harmonised,
            CAST(NULL AS STRING) AS media_buy_targeting_device,
            CAST(NULL AS STRING) AS media_buy_targeting_language,
            CAST(NULL AS STRING) AS media_buy_targeting_audience,
            CAST(NULL AS NUMERIC) AS media_buy_budget,
            CAST(NULL AS STRING) AS media_buy_budget_type,
            CAST(NULL AS STRING) AS media_buy_label,
            CAST(NULL AS STRING) AS media_buy_billing_event,
            CAST(NULL AS STRING) AS media_buy_tracking_tags,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_ads__media_buy") }}

    ),
{% endif %}

{% if var('include_adform', false) %}
    adform AS (

        SELECT

            '1' AS granularity,
            -- Media Buys
            media_buy_id,
            media_buy_name,
            media_buy_name_harmonised,
            CAST(NULL AS STRING) AS media_buy_status,
            media_buy_start_date,
            media_buy_end_date,
            CAST(NULL AS STRING) AS media_buy_type,
            CAST(NULL AS STRING) AS media_buy_format,
            CAST(NULL AS STRING) AS media_buy_section,
            CAST(NULL AS STRING) AS media_buy_goal_value,
            CAST(NULL AS STRING) AS media_buy_cost_model,
            CAST(NULL AS STRING) AS media_buy_external_id,
            CAST(NULL AS STRING) AS media_buy_targeting_type,
            CAST(NULL AS STRING) AS media_buy_targeting_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_min_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_max_age,
            CAST(NULL AS STRING) AS media_buy_targeting_interests,
            CAST(NULL AS STRING) AS media_buy_targeting_gender,
            CAST(NULL AS STRING) AS media_buy_targeting_location,
            CAST(NULL AS STRING) AS media_buy_targeting_country,
            CAST(NULL AS STRING) AS media_buy_targeting_country_harmonised,
            CAST(NULL AS STRING) AS media_buy_targeting_device,
            CAST(NULL AS STRING) AS media_buy_targeting_language,
            CAST(NULL AS STRING) AS media_buy_targeting_audience,
            CAST(NULL AS NUMERIC) AS media_buy_budget,
            CAST(NULL AS STRING) AS media_buy_budget_type,
            CAST(NULL AS STRING) AS media_buy_label,
            CAST(NULL AS STRING) AS media_buy_billing_event,
            CAST(NULL AS STRING) AS media_buy_tracking_tags,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_adform__media_buy") }}

    ),
{% endif %}

{% if var('include_adglow', false) %}
    adglow AS (

        SELECT

            '1' AS granularity,
            -- Media Buys
            media_buy_id,
            media_buy_name,
            media_buy_name AS media_buy_name_harmonised,
            CAST(NULL AS STRING) AS media_buy_status,
            CAST(NULL AS DATE) AS media_buy_start_date,
            CAST(NULL AS DATE) AS media_buy_end_date,
            CAST(NULL AS STRING) AS media_buy_type,
            CAST(NULL AS STRING) AS media_buy_format,
            CAST(NULL AS STRING) AS media_buy_section,
            CAST(NULL AS STRING) AS media_buy_goal_value,
            CAST(NULL AS STRING) AS media_buy_cost_model,
            CAST(NULL AS STRING) AS media_buy_external_id,
            CAST(NULL AS STRING) AS media_buy_targeting_type,
            CAST(NULL AS STRING) AS media_buy_targeting_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_min_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_max_age,
            CAST(NULL AS STRING) AS media_buy_targeting_interests,
            CAST(NULL AS STRING) AS media_buy_targeting_gender,
            CAST(NULL AS STRING) AS media_buy_targeting_location,
            CAST(NULL AS STRING) AS media_buy_targeting_country,
            CAST(NULL AS STRING) AS media_buy_targeting_country_harmonised,
            CAST(NULL AS STRING) AS media_buy_targeting_device,
            CAST(NULL AS STRING) AS media_buy_targeting_language,
            CAST(NULL AS STRING) AS media_buy_targeting_audience,
            CAST(NULL AS NUMERIC) AS media_buy_budget,
            CAST(NULL AS STRING) AS media_buy_budget_type,
            CAST(NULL AS STRING) AS media_buy_label,
            CAST(NULL AS STRING) AS media_buy_billing_event,
            CAST(NULL AS STRING) AS media_buy_tracking_tags,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_adglow__media_buy") }}

    ),
{% endif %}

{% if var('include_adjust', false) %}
    adjust AS (

        SELECT

            '1' AS granularity,
            -- Media Buys
            media_buy_id,
            media_buy_name,
            media_buy_name_harmonised,
            CAST(NULL AS STRING) AS media_buy_status,
            CAST(NULL AS DATE) AS media_buy_start_date,
            CAST(NULL AS DATE) AS media_buy_end_date,
            CAST(NULL AS STRING) AS media_buy_type,
            CAST(NULL AS STRING) AS media_buy_format,
            CAST(NULL AS STRING) AS media_buy_section,
            CAST(NULL AS STRING) AS media_buy_goal_value,
            CAST(NULL AS STRING) AS media_buy_cost_model,
            CAST(NULL AS STRING) AS media_buy_external_id,
            CAST(NULL AS STRING) AS media_buy_targeting_type,
            CAST(NULL AS STRING) AS media_buy_targeting_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_min_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_max_age,
            CAST(NULL AS STRING) AS media_buy_targeting_interests,
            CAST(NULL AS STRING) AS media_buy_targeting_gender,
            CAST(NULL AS STRING) AS media_buy_targeting_location,
            CAST(NULL AS STRING) AS media_buy_targeting_country,
            CAST(NULL AS STRING) AS media_buy_targeting_country_harmonised,
            CAST(NULL AS STRING) AS media_buy_targeting_device,
            CAST(NULL AS STRING) AS media_buy_targeting_language,
            CAST(NULL AS STRING) AS media_buy_targeting_audience,
            CAST(NULL AS NUMERIC) AS media_buy_budget,
            CAST(NULL AS STRING) AS media_buy_budget_type,
            CAST(NULL AS STRING) AS media_buy_label,
            CAST(NULL AS STRING) AS media_buy_billing_event,
            CAST(NULL AS STRING) AS media_buy_tracking_tags,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_adjust__media_buy") }}

    ),
{% endif %}

{% if var('include_amazon_dsp', false) %}
    amazon_dsp AS (

        SELECT

            '1' AS granularity,
            -- Media Buys
            media_buy_id,
            media_buy_name,
            media_buy_name_harmonised,
            CAST(NULL AS STRING) AS media_buy_status,
            media_buy_start_date,
            media_buy_end_date,
            media_buy_type,
            CAST(NULL AS STRING) AS media_buy_format,
            CAST(NULL AS STRING) AS media_buy_section,
            CAST(NULL AS STRING) AS media_buy_goal_value,
            CAST(NULL AS STRING) AS media_buy_cost_model,
            media_buy_external_id,
            CAST(NULL AS STRING) AS media_buy_targeting_type,
            CAST(NULL AS STRING) AS media_buy_targeting_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_min_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_max_age,
            CAST(NULL AS STRING) AS media_buy_targeting_interests,
            CAST(NULL AS STRING) AS media_buy_targeting_gender,
            CAST(NULL AS STRING) AS media_buy_targeting_location,
            CAST(NULL AS STRING) AS media_buy_targeting_country,
            CAST(NULL AS STRING) AS media_buy_targeting_country_harmonised,
            CAST(NULL AS STRING) AS media_buy_targeting_device,
            CAST(NULL AS STRING) AS media_buy_targeting_language,
            CAST(NULL AS STRING) AS media_buy_targeting_audience,
            media_buy_budget,
            CAST(NULL AS STRING) AS media_buy_budget_type,
            CAST(NULL AS STRING) AS media_buy_label,
            CAST(NULL AS STRING) AS media_buy_billing_event,
            CAST(NULL AS STRING) AS media_buy_tracking_tags,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_amazon_dsp__media_buy") }}

    ),
{% endif %}

{% if var('include_apple_search_ads', false) %}
    apple_search_ads AS (

        SELECT

            '1' AS granularity,
            -- Media Buys
            media_buy_id,
            media_buy_name,
            media_buy_name_harmonised,
            media_buy_status,
            media_buy_start_date,
            media_buy_end_date,
            CAST(NULL AS STRING) AS media_buy_type,
            CAST(NULL AS STRING) AS media_buy_format,
            CAST(NULL AS STRING) AS media_buy_section,
            CAST(NULL AS STRING) AS media_buy_goal_value,
            CAST(NULL AS STRING) AS media_buy_cost_model,
            CAST(NULL AS STRING) AS media_buy_external_id,
            CAST(NULL AS STRING) AS media_buy_targeting_type,
            media_buy_targeting_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_min_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_max_age,
            CAST(NULL AS STRING) AS media_buy_targeting_interests,
            media_buy_targeting_gender,
            media_buy_targeting_location,
            media_buy_targeting_country,
            media_buy_targeting_country_harmonised,
            media_buy_targeting_device,
            CAST(NULL AS STRING) AS media_buy_targeting_language,
            CAST(NULL AS STRING) AS media_buy_targeting_audience,
            CAST(NULL AS NUMERIC) AS media_buy_budget,
            CAST(NULL AS STRING) AS media_buy_budget_type,
            CAST(NULL AS STRING) AS media_buy_label,
            CAST(NULL AS STRING) AS media_buy_billing_event,
            CAST(NULL AS STRING) AS media_buy_tracking_tags,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_apple_search_ads__media_buy") }}

    ),
{% endif %}

{% if var('include_facebook_ads', false) %}
    facebook_ads AS (

        SELECT

            '1' AS granularity,
            -- Media Buys
            media_buy_id,
            media_buy_name,
            media_buy_name_harmonised,
            media_buy_status,
            media_buy_start_date,
            media_buy_end_date,
            media_buy_type,
            CAST(NULL AS STRING) AS media_buy_format,
            CAST(NULL AS STRING) AS media_buy_section,
            CAST(NULL AS STRING) AS media_buy_goal_value,
            media_buy_cost_model,
            CAST(NULL AS STRING) AS media_buy_external_id,
            media_buy_targeting_type,
            media_buy_targeting_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_min_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_max_age,
            CAST(NULL AS STRING) AS media_buy_targeting_interests,
            media_buy_targeting_gender,
            media_buy_targeting_location,
            CAST(NULL AS STRING) AS media_buy_targeting_country,
            CAST(NULL AS STRING) AS media_buy_targeting_country_harmonised,
            media_buy_targeting_device,
            media_buy_targeting_language,
            media_buy_targeting_audience,
            media_buy_budget,
            CAST(NULL AS STRING) AS media_buy_budget_type,
            media_buy_label,
            media_buy_billing_event,
            CAST(NULL AS STRING) AS media_buy_tracking_tags,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_facebook_ads__media_buy") }}

    ),
{% endif %}

{% if var('include_linkedin', false) %}
    linkedin AS (

        SELECT

            '1' AS granularity,
            -- Media Buys
            media_buy_id,
            media_buy_name,
            media_buy_name_harmonised,
            CAST(NULL AS STRING) AS media_buy_status,
            CAST(NULL AS DATE) AS media_buy_start_date,
            CAST(NULL AS DATE) AS media_buy_end_date,
            CAST(NULL AS STRING) AS media_buy_type,
            CAST(NULL AS STRING) AS media_buy_format,
            CAST(NULL AS STRING) AS media_buy_section,
            CAST(NULL AS STRING) AS media_buy_goal_value,
            CAST(NULL AS STRING) AS media_buy_cost_model,
            CAST(NULL AS STRING) AS media_buy_external_id,
            CAST(NULL AS STRING) AS media_buy_targeting_type,
            CAST(NULL AS STRING) AS media_buy_targeting_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_min_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_max_age,
            CAST(NULL AS STRING) AS media_buy_targeting_interests,
            CAST(NULL AS STRING) AS media_buy_targeting_gender,
            CAST(NULL AS STRING) AS media_buy_targeting_location,
            CAST(NULL AS STRING) AS media_buy_targeting_country,
            CAST(NULL AS STRING) AS media_buy_targeting_country_harmonised,
            CAST(NULL AS STRING) AS media_buy_targeting_device,
            CAST(NULL AS STRING) AS media_buy_targeting_language,
            CAST(NULL AS STRING) AS media_buy_targeting_audience,
            CAST(NULL AS NUMERIC) AS media_buy_budget,
            CAST(NULL AS STRING) AS media_buy_budget_type,
            CAST(NULL AS STRING) AS media_buy_label,
            CAST(NULL AS STRING) AS media_buy_billing_event,
            CAST(NULL AS STRING) AS media_buy_tracking_tags,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_linkedin__media_buy") }}

    ),
{% endif %}

{% if var('include_microsoft_ads', false) %}
    microsoft_ads AS (

        SELECT

            '1' AS granularity,
            -- Media Buys
            media_buy_id,
            media_buy_name,
            media_buy_name_harmonised,
            media_buy_status,
            CAST(NULL AS DATE) AS media_buy_start_date,
            CAST(NULL AS DATE) AS media_buy_end_date,
            CAST(NULL AS STRING) AS media_buy_type,
            CAST(NULL AS STRING) AS media_buy_format,
            CAST(NULL AS STRING) AS media_buy_section,
            CAST(NULL AS STRING) AS media_buy_goal_value,
            CAST(NULL AS STRING) AS media_buy_cost_model,
            CAST(NULL AS STRING) AS media_buy_external_id,
            CAST(NULL AS STRING) AS media_buy_targeting_type,
            CAST(NULL AS STRING) AS media_buy_targeting_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_min_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_max_age,
            CAST(NULL AS STRING) AS media_buy_targeting_interests,
            CAST(NULL AS STRING) AS media_buy_targeting_gender,
            CAST(NULL AS STRING) AS media_buy_targeting_location,
            CAST(NULL AS STRING) AS media_buy_targeting_country,
            CAST(NULL AS STRING) AS media_buy_targeting_country_harmonised,
            CAST(NULL AS STRING) AS media_buy_targeting_device,
            CAST(NULL AS STRING) AS media_buy_targeting_language,
            CAST(NULL AS STRING) AS media_buy_targeting_audience,
            CAST(NULL AS NUMERIC) AS media_buy_budget,
            CAST(NULL AS STRING) AS media_buy_budget_type,
            CAST(NULL AS STRING) AS media_buy_label,
            CAST(NULL AS STRING) AS media_buy_billing_event,
            CAST(NULL AS STRING) AS media_buy_tracking_tags,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_microsoft_ads__media_buy") }}

    ),
{% endif %}

{% if var('include_pinterest', false) %}
    pinterest AS (

        SELECT

            '1' AS granularity,
            -- Media Buys
            media_buy_id,
            media_buy_name,
            media_buy_name_harmonised,
            media_buy_status,
            media_buy_start_date,
            media_buy_end_date,
            media_buy_type,
            CAST(NULL AS STRING) AS media_buy_format,
            CAST(NULL AS STRING) AS media_buy_section,
            CAST(NULL AS STRING) AS media_buy_goal_value,
            CAST(NULL AS STRING) AS media_buy_cost_model,
            CAST(NULL AS STRING) AS media_buy_external_id,
            media_buy_targeting_type,
            CAST(NULL AS STRING) AS media_buy_targeting_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_min_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_max_age,
            CAST(NULL AS STRING) AS media_buy_targeting_interests,
            media_buy_targeting_gender,
            media_buy_targeting_location,
            CAST(NULL AS STRING) AS media_buy_targeting_country,
            CAST(NULL AS STRING) AS media_buy_targeting_country_harmonised,
            media_buy_targeting_device,
            CAST(NULL AS STRING) AS media_buy_targeting_language,
            CAST(NULL AS STRING) AS media_buy_targeting_audience,
            CAST(NULL AS NUMERIC) AS media_buy_budget,
            media_buy_budget_type,
            CAST(NULL AS STRING) AS media_buy_label,
            media_buy_billing_event,
            CAST(NULL AS STRING) AS media_buy_tracking_tags,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_pinterest__media_buy") }}

    ),
{% endif %}

{% if var('include_sklik', false) %}
    sklik AS (

        SELECT

            '1' AS granularity,
            -- Media Buys
            media_buy_id,
            media_buy_name,
            media_buy_name_harmonised,
            CAST(NULL AS STRING) AS media_buy_status,
            CAST(NULL AS DATE) AS media_buy_start_date,
            CAST(NULL AS DATE) AS media_buy_end_date,
            CAST(NULL AS STRING) AS media_buy_type,
            CAST(NULL AS STRING) AS media_buy_format,
            CAST(NULL AS STRING) AS media_buy_section,
            CAST(NULL AS STRING) AS media_buy_goal_value,
            CAST(NULL AS STRING) AS media_buy_cost_model,
            CAST(NULL AS STRING) AS media_buy_external_id,
            CAST(NULL AS STRING) AS media_buy_targeting_type,
            CAST(NULL AS STRING) AS media_buy_targeting_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_min_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_max_age,
            CAST(NULL AS STRING) AS media_buy_targeting_interests,
            CAST(NULL AS STRING) AS media_buy_targeting_gender,
            CAST(NULL AS STRING) AS media_buy_targeting_location,
            CAST(NULL AS STRING) AS media_buy_targeting_country,
            CAST(NULL AS STRING) AS media_buy_targeting_country_harmonised,
            CAST(NULL AS STRING) AS media_buy_targeting_device,
            CAST(NULL AS STRING) AS media_buy_targeting_language,
            CAST(NULL AS STRING) AS media_buy_targeting_audience,
            CAST(NULL AS NUMERIC) AS media_buy_budget,
            CAST(NULL AS STRING) AS media_buy_budget_type,
            CAST(NULL AS STRING) AS media_buy_label,
            CAST(NULL AS STRING) AS media_buy_billing_event,
            CAST(NULL AS STRING) AS media_buy_tracking_tags,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_sklik__media_buy") }}

    ),
{% endif %}

{% if var('include_snapchat', false) %}
    snapchat AS (

        SELECT

            '1' AS granularity,
            -- Media Buys
            media_buy_id,
            media_buy_name,
            media_buy_name_harmonised,
            media_buy_status,
            media_buy_start_date,
            media_buy_end_date,
            media_buy_type,
            CAST(NULL AS STRING) AS media_buy_format,
            CAST(NULL AS STRING) AS media_buy_section,
            CAST(NULL AS STRING) AS media_buy_goal_value,
            media_buy_cost_model,
            CAST(NULL AS STRING) AS media_buy_external_id,
            CAST(NULL AS STRING) AS media_buy_targeting_type,
            CAST(NULL AS STRING) AS media_buy_targeting_age,
            media_buy_targeting_demographics_min_age,
            media_buy_targeting_demographics_max_age,
            media_buy_targeting_interests,
            media_buy_targeting_gender,
            media_buy_targeting_location,
            CAST(NULL AS STRING) AS media_buy_targeting_country,
            CAST(NULL AS STRING) AS media_buy_targeting_country_harmonised,
            media_buy_targeting_device,
            CAST(NULL AS STRING) AS media_buy_targeting_language,
            CAST(NULL AS STRING) AS media_buy_targeting_audience,
            media_buy_budget,
            CAST(NULL AS STRING) AS media_buy_budget_type,
            CAST(NULL AS STRING) AS media_buy_label,
            CAST(NULL AS STRING) AS media_buy_billing_event,
            CAST(NULL AS STRING) AS media_buy_tracking_tags,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_snapchat__media_buy") }}

    ),
{% endif %}

{% if var('include_tiktok', false) %}
    tiktok AS (

        SELECT

            '1' AS granularity,
            -- Media Buys
            media_buy_id,
            media_buy_name,
            media_buy_name_harmonised,
            CAST(NULL AS STRING) AS media_buy_status,
            media_buy_start_date,
            media_buy_end_date,
            CAST(NULL AS STRING) AS media_buy_type,
            CAST(NULL AS STRING) AS media_buy_format,
            CAST(NULL AS STRING) AS media_buy_section,
            CAST(NULL AS STRING) AS media_buy_goal_value,
            media_buy_cost_model,
            CAST(NULL AS STRING) AS media_buy_external_id,
            CAST(NULL AS STRING) AS media_buy_targeting_type,
            CAST(NULL AS STRING) AS media_buy_targeting_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_min_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_max_age,
            CAST(NULL AS STRING) AS media_buy_targeting_interests,
            CAST(NULL AS STRING) AS media_buy_targeting_gender,
            CAST(NULL AS STRING) AS media_buy_targeting_location,
            CAST(NULL AS STRING) AS media_buy_targeting_country,
            CAST(NULL AS STRING) AS media_buy_targeting_country_harmonised,
            CAST(NULL AS STRING) AS media_buy_targeting_device,
            CAST(NULL AS STRING) AS media_buy_targeting_language,
            CAST(NULL AS STRING) AS media_buy_targeting_audience,
            media_buy_budget,
            CAST(NULL AS STRING) AS media_buy_budget_type,
            CAST(NULL AS STRING) AS media_buy_label,
            media_buy_billing_event,
            CAST(NULL AS STRING) AS media_buy_tracking_tags,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_tiktok__media_buy") }}

    ),
{% endif %}

{% if var('include_google_cm360', false) %}
    google_cm360 AS (

        SELECT

            '1' AS granularity,
            -- Media Buys
            media_buy_id,
            media_buy_name,
            media_buy_name_harmonised,
            CAST(NULL AS STRING) AS media_buy_status,
            CAST(NULL AS DATE) AS media_buy_start_date,
            CAST(NULL AS DATE) AS media_buy_end_date,
            CAST(NULL AS STRING) AS media_buy_type,
            CAST(NULL AS STRING) AS media_buy_format,
            CAST(NULL AS STRING) AS media_buy_section,
            CAST(NULL AS STRING) AS media_buy_goal_value,
            CAST(NULL AS STRING) AS media_buy_cost_model,
            media_buy_external_id,
            CAST(NULL AS STRING) AS media_buy_targeting_type,
            CAST(NULL AS STRING) AS media_buy_targeting_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_min_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_max_age,
            CAST(NULL AS STRING) AS media_buy_targeting_interests,
            CAST(NULL AS STRING) AS media_buy_targeting_gender,
            CAST(NULL AS STRING) AS media_buy_targeting_location,
            CAST(NULL AS STRING) AS media_buy_targeting_country,
            CAST(NULL AS STRING) AS media_buy_targeting_country_harmonised,
            CAST(NULL AS STRING) AS media_buy_targeting_device,
            CAST(NULL AS STRING) AS media_buy_targeting_language,
            CAST(NULL AS STRING) AS media_buy_targeting_audience,
            media_buy_budget,
            CAST(NULL AS STRING) AS media_buy_budget_type,
            CAST(NULL AS STRING) AS media_buy_label,
            CAST(NULL AS STRING) AS media_buy_billing_event,
            CAST(NULL AS STRING) AS media_buy_tracking_tags,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_cm360__media_buy") }}

    ),
{% endif %}

{% if var('include_google_dv360', false) %}
    google_dv360 AS (

        SELECT

            '1' AS granularity,
            -- Media Buys
            media_buy_id,
            media_buy_name,
            media_buy_name_harmonised,
            media_buy_status,
            media_buy_start_date,
            media_buy_end_date,
            media_buy_type,
            media_buy_format,
            CAST(NULL AS STRING) AS media_buy_section,
            CAST(NULL AS STRING) AS media_buy_goal_value,
            CAST(NULL AS STRING) AS media_buy_cost_model,
            CAST(NULL AS STRING) AS media_buy_external_id,
            CAST(NULL AS STRING) AS media_buy_targeting_type,
            CAST(NULL AS STRING) AS media_buy_targeting_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_min_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_max_age,
            CAST(NULL AS STRING) AS media_buy_targeting_interests,
            CAST(NULL AS STRING) AS media_buy_targeting_gender,
            CAST(NULL AS STRING) AS media_buy_targeting_location,
            CAST(NULL AS STRING) AS media_buy_targeting_country,
            CAST(NULL AS STRING) AS media_buy_targeting_country_harmonised,
            CAST(NULL AS STRING) AS media_buy_targeting_device,
            CAST(NULL AS STRING) AS media_buy_targeting_language,
            CAST(NULL AS STRING) AS media_buy_targeting_audience,
            media_buy_budget,
            CAST(NULL AS STRING) AS media_buy_budget_type,
            CAST(NULL AS STRING) AS media_buy_label,
            CAST(NULL AS STRING) AS media_buy_billing_event,
            CAST(NULL AS STRING) AS media_buy_tracking_tags,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_dv360__media_buy") }}

    ),
{% endif %}

{% if var('include_xandr', false) %}
    xandr AS (

        SELECT

            '1' AS granularity,
            -- Media Buys
            media_buy_id,
            media_buy_name,
            media_buy_name_harmonised,
            media_buy_status,
            CAST(NULL AS DATE) AS media_buy_start_date,
            CAST(NULL AS DATE) AS media_buy_end_date,
            media_buy_type,
            CAST(NULL AS STRING) AS media_buy_format,
            CAST(NULL AS STRING) AS media_buy_section,
            CAST(NULL AS STRING) AS media_buy_goal_value,
            CAST(NULL AS STRING) AS media_buy_cost_model,
            CAST(NULL AS STRING) AS media_buy_external_id,
            CAST(NULL AS STRING) AS media_buy_targeting_type,
            CAST(NULL AS STRING) AS media_buy_targeting_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_min_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_max_age,
            CAST(NULL AS STRING) AS media_buy_targeting_interests,
            CAST(NULL AS STRING) AS media_buy_targeting_gender,
            CAST(NULL AS STRING) AS media_buy_targeting_location,
            CAST(NULL AS STRING) AS media_buy_targeting_country,
            CAST(NULL AS STRING) AS media_buy_targeting_country_harmonised,
            CAST(NULL AS STRING) AS media_buy_targeting_device,
            CAST(NULL AS STRING) AS media_buy_targeting_language,
            CAST(NULL AS STRING) AS media_buy_targeting_audience,
            CAST(NULL AS NUMERIC) AS media_buy_budget,
            CAST(NULL AS STRING) AS media_buy_budget_type,
            CAST(NULL AS STRING) AS media_buy_label,
            CAST(NULL AS STRING) AS media_buy_billing_event,
            CAST(NULL AS STRING) AS media_buy_tracking_tags,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_xandr__media_buy") }}

    ),
{% endif %}

{% if var('include_google_ads_youtube', false) %}
    google_ads_youtube AS (

        SELECT

            '1' AS granularity,
            -- Media Buys
            media_buy_id,
            media_buy_name,
            media_buy_name_harmonised,
            CAST(NULL AS STRING) AS media_buy_status,
            CAST(NULL AS DATE) AS media_buy_start_date,
            CAST(NULL AS DATE) AS media_buy_end_date,
            media_buy_type,
            CAST(NULL AS STRING) AS media_buy_format,
            CAST(NULL AS STRING) AS media_buy_section,
            CAST(NULL AS STRING) AS media_buy_goal_value,
            CAST(NULL AS STRING) AS media_buy_cost_model,
            CAST(NULL AS STRING) AS media_buy_external_id,
            CAST(NULL AS STRING) AS media_buy_targeting_type,
            CAST(NULL AS STRING) AS media_buy_targeting_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_min_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_max_age,
            CAST(NULL AS STRING) AS media_buy_targeting_interests,
            CAST(NULL AS STRING) AS media_buy_targeting_gender,
            CAST(NULL AS STRING) AS media_buy_targeting_location,
            CAST(NULL AS STRING) AS media_buy_targeting_country,
            CAST(NULL AS STRING) AS media_buy_targeting_country_harmonised,
            CAST(NULL AS STRING) AS media_buy_targeting_device,
            CAST(NULL AS STRING) AS media_buy_targeting_language,
            CAST(NULL AS STRING) AS media_buy_targeting_audience,
            CAST(NULL AS NUMERIC) AS media_buy_budget,
            CAST(NULL AS STRING) AS media_buy_budget_type,
            CAST(NULL AS STRING) AS media_buy_label,
            CAST(NULL AS STRING) AS media_buy_billing_event,
            CAST(NULL AS STRING) AS media_buy_tracking_tags,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_ads_youtube__media_buy") }}
        {% if var('include_google_ads', false) %}
        WHERE media_buy_id NOT IN (
            SELECT media_buy_id
            FROM {{ ref("dim_google_ads__media_buy") }}
        )
        {% endif %}

    ),
{% endif %}

{% if var('include_google_dv360_youtube', false) %}
    google_dv360_youtube AS (

        SELECT

            '1' AS granularity,
            -- Media Buys
            media_buy_id,
            media_buy_name,
            media_buy_name_harmonised,
            CAST(NULL AS STRING) AS media_buy_status,
            media_buy_start_date,
            media_buy_end_date,
            CAST(NULL AS STRING) AS media_buy_type,
            CAST(NULL AS STRING) AS media_buy_format,
            CAST(NULL AS STRING) AS media_buy_section,
            CAST(NULL AS STRING) AS media_buy_goal_value,
            CAST(NULL AS STRING) AS media_buy_cost_model,
            CAST(NULL AS STRING) AS media_buy_external_id,
            CAST(NULL AS STRING) AS media_buy_targeting_type,
            CAST(NULL AS STRING) AS media_buy_targeting_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_min_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_max_age,
            CAST(NULL AS STRING) AS media_buy_targeting_interests,
            CAST(NULL AS STRING) AS media_buy_targeting_gender,
            CAST(NULL AS STRING) AS media_buy_targeting_location,
            CAST(NULL AS STRING) AS media_buy_targeting_country,
            CAST(NULL AS STRING) AS media_buy_targeting_country_harmonised,
            CAST(NULL AS STRING) AS media_buy_targeting_device,
            CAST(NULL AS STRING) AS media_buy_targeting_language,
            CAST(NULL AS STRING) AS media_buy_targeting_audience,
            media_buy_budget,
            CAST(NULL AS STRING) AS media_buy_budget_type,
            CAST(NULL AS STRING) AS media_buy_label,
            CAST(NULL AS STRING) AS media_buy_billing_event,
            CAST(NULL AS STRING) AS media_buy_tracking_tags,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_dv360_youtube__media_buy") }}

    ),
{% endif %}

{% if var('include_criteo', false) %}
    criteo AS (

        SELECT

            '1' AS granularity,
            -- Media Buys
            media_buy_id,
            media_buy_name,
            media_buy_name_harmonised,
            CAST(NULL AS STRING) AS media_buy_status,
            CAST(NULL AS DATE) AS media_buy_start_date,
            CAST(NULL AS DATE) AS media_buy_end_date,
            media_buy_type,
            CAST(NULL AS STRING) AS media_buy_format,
            CAST(NULL AS STRING) AS media_buy_section,
            CAST(NULL AS STRING) AS media_buy_goal_value,
            CAST(NULL AS STRING) AS media_buy_cost_model,
            CAST(NULL AS STRING) AS media_buy_external_id,
            CAST(NULL AS STRING) AS media_buy_targeting_type,
            CAST(NULL AS STRING) AS media_buy_targeting_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_min_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_max_age,
            CAST(NULL AS STRING) AS media_buy_targeting_interests,
            CAST(NULL AS STRING) AS media_buy_targeting_gender,
            CAST(NULL AS STRING) AS media_buy_targeting_location,
            CAST(NULL AS STRING) AS media_buy_targeting_country,
            CAST(NULL AS STRING) AS media_buy_targeting_country_harmonised,
            CAST(NULL AS STRING) AS media_buy_targeting_device,
            CAST(NULL AS STRING) AS media_buy_targeting_language,
            CAST(NULL AS STRING) AS media_buy_targeting_audience,
            CAST(NULL AS NUMERIC) AS media_buy_budget,
            CAST(NULL AS STRING) AS media_buy_budget_type,
            CAST(NULL AS STRING) AS media_buy_label,
            CAST(NULL AS STRING) AS media_buy_billing_event,
            CAST(NULL AS STRING) AS media_buy_tracking_tags,


            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_criteo__media_buy") }}

    ),
{% endif %}

{% if var('include_line_ads', false) %}
    line_ads AS (

        SELECT

            '1' AS granularity,
            -- Media Buys
            media_buy_id,
            media_buy_name,
            media_buy_name_harmonised,
            CAST(NULL AS STRING) AS media_buy_status,
            CAST(NULL AS DATE) AS media_buy_start_date,
            CAST(NULL AS DATE) AS media_buy_end_date,
            CAST(NULL AS STRING) AS media_buy_type,
            CAST(NULL AS STRING) AS media_buy_format,
            CAST(NULL AS STRING) AS media_buy_section,
            CAST(NULL AS STRING) AS media_buy_goal_value,
            CAST(NULL AS STRING) AS media_buy_cost_model,
            CAST(NULL AS STRING) AS media_buy_external_id,
            CAST(NULL AS STRING) AS media_buy_targeting_type,
            CAST(NULL AS STRING) AS media_buy_targeting_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_min_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_max_age,
            CAST(NULL AS STRING) AS media_buy_targeting_interests,
            CAST(NULL AS STRING) AS media_buy_targeting_gender,
            CAST(NULL AS STRING) AS media_buy_targeting_location,
            CAST(NULL AS STRING) AS media_buy_targeting_country,
            CAST(NULL AS STRING) AS media_buy_targeting_country_harmonised,
            CAST(NULL AS STRING) AS media_buy_targeting_device,
            CAST(NULL AS STRING) AS media_buy_targeting_language,
            CAST(NULL AS STRING) AS media_buy_targeting_audience,
            CAST(NULL AS NUMERIC) AS media_buy_budget,
            CAST(NULL AS STRING) AS media_buy_budget_type,
            CAST(NULL AS STRING) AS media_buy_label,
            CAST(NULL AS STRING) AS media_buy_billing_event,
            CAST(NULL AS STRING) AS media_buy_tracking_tags,


            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_line_ads__media_buy") }}

    ),
{% endif %}

{% if var('include_google_sa360', false) %}
    google_sa360 AS (

        SELECT

            '1' AS granularity,
            -- Media Buys
            media_buy_id,
            media_buy_name,
            media_buy_name_harmonised,
            CAST(NULL AS STRING) AS media_buy_status,
            CAST(NULL AS DATE) AS media_buy_start_date,
            CAST(NULL AS DATE) AS media_buy_end_date,
            media_buy_type,
            CAST(NULL AS STRING) AS media_buy_format,
            CAST(NULL AS STRING) AS media_buy_section,
            CAST(NULL AS STRING) AS media_buy_goal_value,
            CAST(NULL AS STRING) AS media_buy_cost_model,
            CAST(NULL AS STRING) AS media_buy_external_id,
            CAST(NULL AS STRING) AS media_buy_targeting_type,
            CAST(NULL AS STRING) AS media_buy_targeting_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_min_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_max_age,
            CAST(NULL AS STRING) AS media_buy_targeting_interests,
            CAST(NULL AS STRING) AS media_buy_targeting_gender,
            CAST(NULL AS STRING) AS media_buy_targeting_location,
            CAST(NULL AS STRING) AS media_buy_targeting_country,
            CAST(NULL AS STRING) AS media_buy_targeting_country_harmonised,
            CAST(NULL AS STRING) AS media_buy_targeting_device,
            CAST(NULL AS STRING) AS media_buy_targeting_language,
            CAST(NULL AS STRING) AS media_buy_targeting_audience,
            CAST(NULL AS NUMERIC) AS media_buy_budget,
            CAST(NULL AS STRING) AS media_buy_budget_type,
            CAST(NULL AS STRING) AS media_buy_label,
            CAST(NULL AS STRING) AS media_buy_billing_event,
            CAST(NULL AS STRING) AS media_buy_tracking_tags,


            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_sa360__media_buy") }}
        WHERE
            1 = 1
            {{- sa360_site_exclusions(google_ads_table=google_ads_table, microsoft_ads_table=microsoft_ads_table) }}

    ),
{% endif %}

{% if var('include_ttd', false) %}
    ttd AS (

        SELECT

            '1' AS granularity,
            -- Media Buys
            media_buy_id,
            media_buy_name,
            media_buy_name_harmonised,
            CAST(NULL AS STRING) AS media_buy_status,
            CAST(NULL AS DATE) AS media_buy_start_date,
            CAST(NULL AS DATE) AS media_buy_end_date,
            media_buy_type,
            media_buy_format,
            CAST(NULL AS STRING) AS media_buy_section,
            CAST(NULL AS STRING) AS media_buy_goal_value,
            CAST(NULL AS STRING) AS media_buy_cost_model,
            CAST(NULL AS STRING) AS media_buy_external_id,
            CAST(NULL AS STRING) AS media_buy_targeting_type,
            CAST(NULL AS STRING) AS media_buy_targeting_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_min_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_max_age,
            CAST(NULL AS STRING) AS media_buy_targeting_interests,
            CAST(NULL AS STRING) AS media_buy_targeting_gender,
            CAST(NULL AS STRING) AS media_buy_targeting_location,
            CAST(NULL AS STRING) AS media_buy_targeting_country,
            CAST(NULL AS STRING) AS media_buy_targeting_country_harmonised,
            CAST(NULL AS STRING) AS media_buy_targeting_device,
            CAST(NULL AS STRING) AS media_buy_targeting_language,
            CAST(NULL AS STRING) AS media_buy_targeting_audience,
            CAST(NULL AS NUMERIC) AS media_buy_budget,
            CAST(NULL AS STRING) AS media_buy_budget_type,
            CAST(NULL AS STRING) AS media_buy_label,
            CAST(NULL AS STRING) AS media_buy_billing_event,
            CAST(NULL AS STRING) AS media_buy_tracking_tags,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_ttd__media_buy") }}

    ),
{% endif %}

{% if var('include_flashtalking', false) %}
    flashtalking AS (

        SELECT

            '1' AS granularity,
            -- Media Buys
            media_buy_id,
            media_buy_name,
            media_buy_name_harmonised,
            CAST(NULL AS STRING) AS media_buy_status,
            CAST(NULL AS DATE) AS media_buy_start_date,
            CAST(NULL AS DATE) AS media_buy_end_date,
            CAST(NULL AS STRING) AS media_buy_type,
            CAST(NULL AS STRING) AS media_buy_format,
            CAST(NULL AS STRING) AS media_buy_section,
            CAST(NULL AS STRING) AS media_buy_goal_value,
            media_buy_cost_model,
            CAST(NULL AS STRING) AS media_buy_external_id,
            CAST(NULL AS STRING) AS media_buy_targeting_type,
            CAST(NULL AS STRING) AS media_buy_targeting_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_min_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_max_age,
            CAST(NULL AS STRING) AS media_buy_targeting_interests,
            CAST(NULL AS STRING) AS media_buy_targeting_gender,
            CAST(NULL AS STRING) AS media_buy_targeting_location,
            CAST(NULL AS STRING) AS media_buy_targeting_country,
            CAST(NULL AS STRING) AS media_buy_targeting_country_harmonised,
            CAST(NULL AS STRING) AS media_buy_targeting_device,
            CAST(NULL AS STRING) AS media_buy_targeting_language,
            CAST(NULL AS STRING) AS media_buy_targeting_audience,
            CAST(NULL AS NUMERIC) AS media_buy_budget,
            CAST(NULL AS STRING) AS media_buy_budget_type,
            CAST(NULL AS STRING) AS media_buy_label,
            CAST(NULL AS STRING) AS media_buy_billing_event,
            CAST(NULL AS STRING) AS media_buy_tracking_tags,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_flashtalking__media_buy") }}

    ),
{% endif %}

{% if var('include_twitter_ads', false) %}
    twitter_ads AS (

        SELECT

            '1' AS granularity,
            -- Media Buys
            media_buy_id,
            media_buy_name,
            media_buy_name_harmonised,
            CAST(NULL AS STRING) AS media_buy_status,
            media_buy_start_date,
            media_buy_end_date,
            media_buy_type,
            CAST(NULL AS STRING) AS media_buy_format,
            media_buy_section,
            CAST(NULL AS STRING) AS media_buy_goal_value,
            CAST(NULL AS STRING) AS media_buy_cost_model,
            CAST(NULL AS STRING) AS media_buy_external_id,
            CAST(NULL AS STRING) AS media_buy_targeting_type,
            CAST(NULL AS STRING) AS media_buy_targeting_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_min_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_max_age,
            CAST(NULL AS STRING) AS media_buy_targeting_interests,
            CAST(NULL AS STRING) AS media_buy_targeting_gender,
            CAST(NULL AS STRING) AS media_buy_targeting_location,
            CAST(NULL AS STRING) AS media_buy_targeting_country,
            CAST(NULL AS STRING) AS media_buy_targeting_country_harmonised,
            CAST(NULL AS STRING) AS media_buy_targeting_device,
            CAST(NULL AS STRING) AS media_buy_targeting_language,
            CAST(NULL AS STRING) AS media_buy_targeting_audience,
            media_buy_budget,
            CAST(NULL AS STRING) AS media_buy_budget_type,
            CAST(NULL AS STRING) AS media_buy_label,
            CAST(NULL AS STRING) AS media_buy_billing_event,
            media_buy_tracking_tags,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_twitter_ads__media_buy") }}

    ),
{% endif %}

{% if var('include_teads', false) %}
    teads AS (

        SELECT

            '1' AS granularity,
            -- Media Buys
            media_buy_id,
            media_buy_name,
            media_buy_name_harmonised,
            CAST(NULL AS STRING) AS media_buy_status,
            CAST(NULL AS DATE) media_buy_start_date,
            CAST(NULL AS DATE) media_buy_end_date,
            CAST(NULL AS STRING) AS media_buy_type,
            CAST(NULL AS STRING) AS media_buy_format,
            CAST(NULL AS STRING) AS media_buy_section,
            CAST(NULL AS STRING) AS media_buy_goal_value,
            CAST(NULL AS STRING) AS media_buy_cost_model,
            CAST(NULL AS STRING) AS media_buy_external_id,
            CAST(NULL AS STRING) AS media_buy_targeting_type,
            CAST(NULL AS STRING) AS media_buy_targeting_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_min_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_max_age,
            CAST(NULL AS STRING) AS media_buy_targeting_interests,
            CAST(NULL AS STRING) AS media_buy_targeting_gender,
            CAST(NULL AS STRING) AS media_buy_targeting_location,
            CAST(NULL AS STRING) AS media_buy_targeting_country,
            CAST(NULL AS STRING) AS media_buy_targeting_country_harmonised,
            CAST(NULL AS STRING) AS media_buy_targeting_device,
            CAST(NULL AS STRING) AS media_buy_targeting_language,
            CAST(NULL AS STRING) AS media_buy_targeting_audience,
            CAST(NULL AS NUMERIC) AS media_buy_budget,
            CAST(NULL AS STRING) AS media_buy_budget_type,
            CAST(NULL AS STRING) AS media_buy_label,
            CAST(NULL AS STRING) AS media_buy_billing_event,
            CAST(NULL AS STRING) AS media_buy_tracking_tags,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_teads__media_buy") }}

    ),
{% endif %}

{% if var('include_reddit', false) %}
    reddit AS (

        SELECT

            '1' AS granularity,
            -- Media Buys
            media_buy_id,
            media_buy_name,
            media_buy_name_harmonised,
            CAST(NULL AS STRING) AS media_buy_status,
            media_buy_start_date,
            media_buy_end_date,
            CAST(NULL AS STRING) AS media_buy_type,
            CAST(NULL AS STRING) AS media_buy_format,
            CAST(NULL AS STRING) AS media_buy_section,
            media_buy_goal_value,
            CAST(NULL AS STRING) AS media_buy_cost_model,
            CAST(NULL AS STRING) AS media_buy_external_id,
            CAST(NULL AS STRING) AS media_buy_targeting_type,
            CAST(NULL AS STRING) AS media_buy_targeting_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_min_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_max_age,
            CAST(NULL AS STRING) AS media_buy_targeting_interests,
            CAST(NULL AS STRING) AS media_buy_targeting_gender,
            CAST(NULL AS STRING) AS media_buy_targeting_location,
            CAST(NULL AS STRING) AS media_buy_targeting_country,
            CAST(NULL AS STRING) AS media_buy_targeting_country_harmonised,
            CAST(NULL AS STRING) AS media_buy_targeting_device,
            CAST(NULL AS STRING) AS media_buy_targeting_language,
            CAST(NULL AS STRING) AS media_buy_targeting_audience,
            CAST(NULL AS NUMERIC) AS media_buy_budget,
            CAST(NULL AS STRING) AS media_buy_budget_type,
            CAST(NULL AS STRING) AS media_buy_label,
            CAST(NULL AS STRING) AS media_buy_billing_event,
            CAST(NULL AS STRING) AS media_buy_tracking_tags,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_reddit__media_buy") }}

    ),
{% endif %}

{% if var('include_gemius', false) %}
    gemius AS (

        SELECT

            '1' AS granularity,
            -- Media Buys
            media_buy_id,
            media_buy_name,
            media_buy_name_harmonised,
            CAST(NULL AS STRING) AS media_buy_status,
            CAST(NULL AS DATE) AS media_buy_start_date,
            CAST(NULL AS DATE) AS media_buy_end_date,
            CAST(NULL AS STRING) AS media_buy_type,
            CAST(NULL AS STRING) AS media_buy_format,
            CAST(NULL AS STRING) AS media_buy_section,
            CAST(NULL AS STRING) AS media_buy_goal_value,
            CAST(NULL AS STRING) AS media_buy_cost_model,
            CAST(NULL AS STRING) AS media_buy_external_id,
            CAST(NULL AS STRING) AS media_buy_targeting_type,
            CAST(NULL AS STRING) AS media_buy_targeting_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_min_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_max_age,
            CAST(NULL AS STRING) AS media_buy_targeting_interests,
            CAST(NULL AS STRING) AS media_buy_targeting_gender,
            CAST(NULL AS STRING) AS media_buy_targeting_location,
            CAST(NULL AS STRING) AS media_buy_targeting_country,
            CAST(NULL AS STRING) AS media_buy_targeting_country_harmonised,
            CAST(NULL AS STRING) AS media_buy_targeting_device,
            CAST(NULL AS STRING) AS media_buy_targeting_language,
            CAST(NULL AS STRING) AS media_buy_targeting_audience,
            CAST(NULL AS NUMERIC) AS media_buy_budget,
            CAST(NULL AS STRING) AS media_buy_budget_type,
            CAST(NULL AS STRING) AS media_buy_label,
            CAST(NULL AS STRING) AS media_buy_billing_event,
            CAST(NULL AS STRING) AS media_buy_tracking_tags,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_gemius__media_buy") }}

    ),
{% endif %}

{% if var('include_site_serve', false) %}
    site_serve AS (

        SELECT

            '2' AS granularity,
            -- Media Buys
            media_buy_id,
            media_buy_name,
            media_buy_name AS media_buy_name_harmonised,
            CAST(NULL AS STRING) AS media_buy_status,
            CAST(NULL AS DATE) AS media_buy_start_date,
            CAST(NULL AS DATE) AS media_buy_end_date,
            CAST(NULL AS STRING) AS media_buy_type,
            CAST(NULL AS STRING) AS media_buy_format,
            CAST(NULL AS STRING) AS media_buy_section,
            CAST(NULL AS STRING) AS media_buy_goal_value,
            CAST(NULL AS STRING) AS media_buy_cost_model,
            CAST(NULL AS STRING) AS media_buy_external_id,
            CAST(NULL AS STRING) AS media_buy_targeting_type,
            CAST(NULL AS STRING) AS media_buy_targeting_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_min_age,
            CAST(NULL AS STRING) AS media_buy_targeting_demographics_max_age,
            CAST(NULL AS STRING) AS media_buy_targeting_interests,
            CAST(NULL AS STRING) AS media_buy_targeting_gender,
            CAST(NULL AS STRING) AS media_buy_targeting_location,
            CAST(NULL AS STRING) AS media_buy_targeting_country,
            CAST(NULL AS STRING) AS media_buy_targeting_country_harmonised,
            CAST(NULL AS STRING) AS media_buy_targeting_device,
            CAST(NULL AS STRING) AS media_buy_targeting_language,
            CAST(NULL AS STRING) AS media_buy_targeting_audience,
            CAST(NULL AS NUMERIC) AS media_buy_budget,
            CAST(NULL AS STRING) AS media_buy_budget_type,
            CAST(NULL AS STRING) AS media_buy_label,
            CAST(NULL AS STRING) AS media_buy_billing_event,
            CAST(NULL AS STRING) AS media_buy_tracking_tags,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_site_serve__media_buy") }}

    ),
{% endif %}

unioned AS (

    {{ union_ctes(ctes = enabled_packages) }}

),

default_record AS (
    SELECT
        granularity,
        media_buy_id,
        media_buy_name,
        media_buy_name_harmonised,
        media_buy_status,
        media_buy_start_date,
        media_buy_end_date,
        media_buy_type,
        media_buy_format,
        media_buy_section,
        media_buy_goal_value,
        media_buy_cost_model,
        media_buy_external_id,
        media_buy_targeting_type,
        media_buy_targeting_age,
        media_buy_targeting_demographics_min_age,
        media_buy_targeting_demographics_max_age,
        media_buy_targeting_interests,
        media_buy_targeting_gender,
        media_buy_targeting_location,
        media_buy_targeting_country,
        media_buy_targeting_country_harmonised,
        media_buy_targeting_device,
        media_buy_targeting_language,
        media_buy_targeting_audience,
        media_buy_budget,
        media_buy_budget_type,
        media_buy_label,
        media_buy_billing_event,
        media_buy_tracking_tags,
        insertion_timestamp
    FROM unioned
    UNION ALL
    SELECT
        'N/A' AS granularity,
        'N/A' AS media_buy_id,
        'N/A' AS media_buy_name,
        'N/A' AS media_buy_name_harmonised,
        'N/A' AS media_buy_status,
        '1900-01-01' AS media_buy_start_date,
        '9999-12-31' AS media_buy_end_date,
        'N/A' AS media_buy_type,
        'N/A' AS media_buy_format,
        'N/A' AS media_buy_section,
        'N/A' AS media_buy_goal_value,
        'N/A' AS media_buy_cost_model,
        'N/A' AS media_buy_external_id,
        'N/A' AS media_buy_targeting_type,
        'N/A' AS media_buy_targeting_age,
        'N/A' AS media_buy_targeting_demographics_min_age,
        'N/A' AS media_buy_targeting_demographics_max_age,
        'N/A' AS media_buy_targeting_interests,
        'N/A' AS media_buy_targeting_gender,
        'N/A' AS media_buy_targeting_location,
        'N/A' AS media_buy_targeting_country,
        'N/A' AS media_buy_targeting_country_harmonised,
        'N/A' AS media_buy_targeting_device,
        'N/A' AS media_buy_targeting_language,
        'N/A' AS media_buy_targeting_audience,
        0 AS media_buy_budget,
        'N/A' AS media_buy_budget_type,
        'N/A' AS media_buy_label,
        'N/A' AS media_buy_billing_event,
        'N/A' AS media_buy_tracking_tags,
        CURRENT_TIMESTAMP() AS insertion_timestamp
),

dedup AS (
    SELECT
        * EXCEPT (insertion_timestamp),
        ROW_NUMBER() OVER (
            PARTITION BY media_buy_id
            ORDER BY granularity ASC, insertion_timestamp DESC   -- Prioritise all platforms over SSI.
        ) AS row_num
    FROM default_record
    QUALIFY row_num = 1
)

SELECT
    * EXCEPT (row_num, granularity),
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM dedup
