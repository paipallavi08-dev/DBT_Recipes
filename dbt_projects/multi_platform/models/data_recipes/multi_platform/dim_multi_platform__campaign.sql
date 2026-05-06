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
    'xandr',
    'gemius'
] %}
{% set enabled_packages = get_enabled_packages(platforms) %}
{% set is_enabled = check_any_platform_enabled(platforms) %}

/*
google_ads_table and microsoft_ads_table variables are used in the sa360 cte
to avoid any compilation error while using ref() within a conditional block 
in sa360_site_exclusions macro
*/

{% if var('include_google_ads', false) %}
    {% set google_ads_table = ref('dim_google_ads__campaign') %}
{% else %}
    {% set google_ads_table = none %}
{% endif %}

{% if var('include_microsoft_ads', false) %}
    {% set microsoft_ads_table = ref('dim_microsoft_ads__campaign') %}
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
            -- Campaigns
            campaign_id,
            campaign_name,
            campaign_name_harmonised,
            campaign_status,
            campaign_start_date,
            campaign_end_date,
            CAST(NULL AS DATE) AS campaign_created_date,
            campaign_type,
            CAST(NULL AS STRING) AS campaign_category,
            campaign_budget,
            CAST(NULL AS STRING) AS campaign_currency,
            CAST(NULL AS STRING) AS campaign_external_id,
            CAST(NULL AS STRING) AS campaign_partner_id,
            CAST(NULL AS STRING) AS campaign_partner_name,
            campaign_bid_strategy_type,
            campaign_bid_strategy_type_harmonised,
            campaign_goal_type,
            CAST(NULL AS STRING) AS campaign_cost_type,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_excluded,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_included,
            CAST(NULL AS STRING) AS campaign_label,
            CAST(NULL AS STRING) AS campaign_buying_type,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_ads__campaign") }}

    ),
{% endif %}

{% if var('include_adglow', false) %}
    adglow AS (
        SELECT

            '1' AS granularity,
            -- Campaigns
            campaign_id,
            campaign_name,
            campaign_name AS campaign_name_harmonised,
            campaign_status,
            campaign_start_date,
            campaign_end_date,
            CAST(NULL AS DATE) AS campaign_created_date,
            CAST(NULL AS STRING) AS campaign_type,
            CAST(NULL AS STRING) AS campaign_category,
            CAST(NULL AS NUMERIC) AS campaign_budget,
            CAST(NULL AS STRING) AS campaign_currency,
            CAST(NULL AS STRING) AS campaign_external_id,
            CAST(NULL AS STRING) AS campaign_partner_id,
            CAST(NULL AS STRING) AS campaign_partner_name,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type_harmonised,
            CAST(NULL AS STRING) AS campaign_goal_type,
            CAST(NULL AS STRING) AS campaign_cost_type,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_excluded,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_included,
            CAST(NULL AS STRING) AS campaign_label,
            CAST(NULL AS STRING) AS campaign_buying_type,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_adglow__campaign") }}
    ),
{% endif %}

{% if var('include_adform', false) %}
    adform AS (

        SELECT

            '1' AS granularity,
            -- Campaigns
            campaign_id,
            campaign_name,
            campaign_name_harmonised,
            CAST(NULL AS STRING) AS campaign_status,
            campaign_start_date,
            campaign_end_date,
            CAST(NULL AS DATE) AS campaign_created_date,
            campaign_type,
            CAST(NULL AS STRING) AS campaign_category,
            campaign_budget,
            campaign_currency,
            CAST(NULL AS STRING) AS campaign_external_id,
            CAST(NULL AS STRING) AS campaign_partner_id,
            CAST(NULL AS STRING) AS campaign_partner_name,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type_harmonised,
            CAST(NULL AS STRING) AS campaign_goal_type,
            CAST(NULL AS STRING) AS campaign_cost_type,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_excluded,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_included,
            CAST(NULL AS STRING) AS campaign_label,
            CAST(NULL AS STRING) AS campaign_buying_type,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_adform__campaign") }}

    ),
{% endif %}

{% if var('include_adjust', false) %}
    adjust AS (

        SELECT

            '1' AS granularity,
            -- Campaigns
            campaign_id,
            campaign_name,
            campaign_name_harmonised,
            CAST(NULL AS STRING) AS campaign_status,
            CAST(NULL AS DATE) AS campaign_start_date,
            CAST(NULL AS DATE) AS campaign_end_date,
            CAST(NULL AS DATE) AS campaign_created_date,
            CAST(NULL AS STRING) AS campaign_type,
            CAST(NULL AS STRING) AS campaign_category,
            CAST(NULL AS NUMERIC) AS campaign_budget,
            CAST(NULL AS STRING) AS campaign_currency,
            CAST(NULL AS STRING) AS campaign_external_id,
            CAST(NULL AS STRING) AS campaign_partner_id,
            CAST(NULL AS STRING) AS campaign_partner_name,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type_harmonised,
            CAST(NULL AS STRING) AS campaign_goal_type,
            CAST(NULL AS STRING) AS campaign_cost_type,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_excluded,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_included,
            CAST(NULL AS STRING) AS campaign_label,
            CAST(NULL AS STRING) AS campaign_buying_type,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_adjust__campaign") }}

    ),
{% endif %}

{% if var('include_amazon_dsp', false) %}
    amazon_dsp AS (

        SELECT

            '1' AS granularity,
            -- Campaigns
            campaign_id,
            campaign_name,
            campaign_name_harmonised,
            CAST(NULL AS STRING) AS campaign_status,
            campaign_start_date,
            campaign_end_date,
            CAST(NULL AS DATE) AS campaign_created_date,
            CAST(NULL AS STRING) AS campaign_type,
            CAST(NULL AS STRING) AS campaign_category,
            campaign_budget,
            campaign_currency,
            campaign_external_id,
            CAST(NULL AS STRING) AS campaign_partner_id,
            CAST(NULL AS STRING) AS campaign_partner_name,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type_harmonised,
            CAST(NULL AS STRING) AS campaign_goal_type,
            CAST(NULL AS STRING) AS campaign_cost_type,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_excluded,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_included,
            CAST(NULL AS STRING) AS campaign_label,
            CAST(NULL AS STRING) AS campaign_buying_type,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_amazon_dsp__campaign") }}

    ),
{% endif %}

{% if var('include_apple_search_ads', false) %}
    apple_search_ads AS (

        SELECT

            '1' AS granularity,
            -- Campaigns
            campaign_id,
            campaign_name,
            campaign_name_harmonised,
            campaign_status,
            campaign_start_date,
            campaign_end_date,
            CAST(NULL AS DATE) AS campaign_created_date,
            campaign_type,
            CAST(NULL AS STRING) AS campaign_category,
            campaign_budget,
            CAST(NULL AS STRING) AS campaign_currency,
            CAST(NULL AS STRING) AS campaign_external_id,
            CAST(NULL AS STRING) AS campaign_partner_id,
            CAST(NULL AS STRING) AS campaign_partner_name,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type_harmonised,
            CAST(NULL AS STRING) AS campaign_goal_type,
            CAST(NULL AS STRING) AS campaign_cost_type,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_excluded,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_included,
            CAST(NULL AS STRING) AS campaign_label,
            CAST(NULL AS STRING) AS campaign_buying_type,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_apple_search_ads__campaign") }}

    ),
{% endif %}

{% if var('include_facebook_ads', false) %}
    facebook_ads AS (

        SELECT

            '1' AS granularity,
            -- Campaigns
            campaign_id,
            campaign_name,
            campaign_name_harmonised,
            campaign_status,
            campaign_start_date,
            campaign_end_date,
            CAST(NULL AS DATE) AS campaign_created_date,
            CAST(NULL AS STRING) AS campaign_type,
            campaign_category,
            campaign_budget,
            CAST(NULL AS STRING) AS campaign_currency,
            CAST(NULL AS STRING) AS campaign_external_id,
            CAST(NULL AS STRING) AS campaign_partner_id,
            CAST(NULL AS STRING) AS campaign_partner_name,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type_harmonised,
            CAST(NULL AS STRING) AS campaign_goal_type,
            CAST(NULL AS STRING) AS campaign_cost_type,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_excluded,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_included,
            campaign_label,
            campaign_buying_type,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_facebook_ads__campaign") }}

    ),
{% endif %}

{% if var('include_linkedin', false) %}
    linkedin AS (

        SELECT

            '1' AS granularity,
            -- Campaigns
            campaign_id,
            campaign_name,
            campaign_name_harmonised,
            campaign_status,
            campaign_start_date,
            campaign_end_date,
            CAST(NULL AS DATE) AS campaign_created_date,
            campaign_type,
            campaign_category,
            campaign_budget,
            CAST(NULL AS STRING) AS campaign_currency,
            CAST(NULL AS STRING) AS campaign_external_id,
            CAST(NULL AS STRING) AS campaign_partner_id,
            CAST(NULL AS STRING) AS campaign_partner_name,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type_harmonised,
            CAST(NULL AS STRING) AS campaign_goal_type,
            campaign_cost_type,
            campaign_targeting_criteria_excluded,
            campaign_targeting_criteria_included,
            CAST(NULL AS STRING) AS campaign_label,
            CAST(NULL AS STRING) AS campaign_buying_type,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_linkedin__campaign") }}

    ),
{% endif %}

{% if var('include_microsoft_ads', false) %}
    microsoft_ads AS (

        SELECT

            '1' AS granularity,
            -- Campaigns
            campaign_id,
            campaign_name,
            campaign_name_harmonised,
            CAST(NULL AS STRING) AS campaign_status,
            CAST(NULL AS DATE) AS campaign_start_date,
            CAST(NULL AS DATE) AS campaign_end_date,
            CAST(NULL AS DATE) AS campaign_created_date,
            campaign_type,
            campaign_category,
            CAST(NULL AS NUMERIC) AS campaign_budget,
            CAST(NULL AS STRING) AS campaign_currency,
            CAST(NULL AS STRING) AS campaign_external_id,
            CAST(NULL AS STRING) AS campaign_partner_id,
            CAST(NULL AS STRING) AS campaign_partner_name,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type_harmonised,
            campaign_goal_type,
            CAST(NULL AS STRING) AS campaign_cost_type,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_excluded,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_included,
            CAST(NULL AS STRING) AS campaign_label,
            CAST(NULL AS STRING) AS campaign_buying_type,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_microsoft_ads__campaign") }}

    ),
{% endif %}

{% if var('include_pinterest', false) %}
    pinterest AS (

        SELECT

            '1' AS granularity,
            -- Campaigns
            campaign_id,
            campaign_name,
            campaign_name_harmonised,
            campaign_status,
            campaign_start_date,
            campaign_end_date,
            campaign_created_date,
            campaign_type,
            campaign_category,
            campaign_budget,
            CAST(NULL AS STRING) AS campaign_currency,
            CAST(NULL AS STRING) AS campaign_external_id,
            CAST(NULL AS STRING) AS campaign_partner_id,
            CAST(NULL AS STRING) AS campaign_partner_name,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type_harmonised,
            CAST(NULL AS STRING) AS campaign_goal_type,
            CAST(NULL AS STRING) AS campaign_cost_type,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_excluded,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_included,
            CAST(NULL AS STRING) AS campaign_label,
            CAST(NULL AS STRING) AS campaign_buying_type,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_pinterest__campaign") }}

    ),
{% endif %}

{% if var('include_sklik', false) %}
    sklik AS (

        SELECT

            '1' AS granularity,
            -- Advertisers
            campaign_id,
            campaign_name,
            campaign_name_harmonised,
            CAST(NULL AS STRING) AS campaign_status,
            CAST(NULL AS DATE) AS campaign_start_date,
            CAST(NULL AS DATE) AS campaign_end_date,
            CAST(NULL AS DATE) AS campaign_created_date,
            campaign_type,
            CAST(NULL AS STRING) AS campaign_category,
            CAST(NULL AS NUMERIC) AS campaign_budget,
            CAST(NULL AS STRING) AS campaign_currency,
            CAST(NULL AS STRING) AS campaign_external_id,
            CAST(NULL AS STRING) AS campaign_partner_id,
            CAST(NULL AS STRING) AS campaign_partner_name,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type_harmonised,
            CAST(NULL AS STRING) AS campaign_goal_type,
            CAST(NULL AS STRING) AS campaign_cost_type,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_excluded,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_included,
            CAST(NULL AS STRING) AS campaign_label,
            CAST(NULL AS STRING) AS campaign_buying_type,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_sklik__campaign") }}

    ),
{% endif %}

{% if var('include_snapchat', false) %}
    snapchat AS (

        SELECT

            '1' AS granularity,
            -- Advertisers
            campaign_id,
            campaign_name,
            campaign_name_harmonised,
            campaign_status,
            campaign_start_date,
            campaign_end_date,
            CAST(NULL AS DATE) AS campaign_created_date,
            CAST(NULL AS STRING) AS campaign_type,
            campaign_category,
            campaign_budget,
            CAST(NULL AS STRING) AS campaign_currency,
            CAST(NULL AS STRING) AS campaign_external_id,
            CAST(NULL AS STRING) AS campaign_partner_id,
            CAST(NULL AS STRING) AS campaign_partner_name,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type_harmonised,
            CAST(NULL AS STRING) AS campaign_goal_type,
            CAST(NULL AS STRING) AS campaign_cost_type,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_excluded,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_included,
            CAST(NULL AS STRING) AS campaign_label,
            CAST(NULL AS STRING) AS campaign_buying_type,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_snapchat__campaign") }}

    ),
{% endif %}

{% if var('include_tiktok', false) %}
    tiktok AS (

        SELECT

            '1' AS granularity,
            -- Advertisers
            campaign_id,
            campaign_name,
            campaign_name_harmonised,
            CAST(NULL AS STRING) AS campaign_status,
            CAST(NULL AS DATE) AS campaign_start_date,
            CAST(NULL AS DATE) AS campaign_end_date,
            CAST(NULL AS DATE) AS campaign_created_date,
            campaign_type,
            campaign_category,
            campaign_budget,
            CAST(NULL AS STRING) AS campaign_currency,
            CAST(NULL AS STRING) AS campaign_external_id,
            CAST(NULL AS STRING) AS campaign_partner_id,
            CAST(NULL AS STRING) AS campaign_partner_name,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type_harmonised,
            CAST(NULL AS STRING) AS campaign_goal_type,
            CAST(NULL AS STRING) AS campaign_cost_type,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_excluded,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_included,
            CAST(NULL AS STRING) AS campaign_label,
            CAST(NULL AS STRING) AS campaign_buying_type,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_tiktok__campaign") }}

    ),
{% endif %}

{% if var('include_google_cm360', false) %}
    google_cm360 AS (

        SELECT

            '1' AS granularity,
            -- Advertisers
            campaign_id,
            campaign_name,
            campaign_name_harmonised,
            CAST(NULL AS STRING) AS campaign_status,
            campaign_start_date,
            campaign_end_date,
            CAST(NULL AS DATE) AS campaign_created_date,
            CAST(NULL AS STRING) AS campaign_type,
            CAST(NULL AS STRING) AS campaign_category,
            CAST(NULL AS NUMERIC) AS campaign_budget,
            CAST(NULL AS STRING) AS campaign_currency,
            CAST(NULL AS STRING) AS campaign_external_id,
            CAST(NULL AS STRING) AS campaign_partner_id,
            CAST(NULL AS STRING) AS campaign_partner_name,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type_harmonised,
            CAST(NULL AS STRING) AS campaign_goal_type,
            CAST(NULL AS STRING) AS campaign_cost_type,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_excluded,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_included,
            CAST(NULL AS STRING) AS campaign_label,
            CAST(NULL AS STRING) AS campaign_buying_type,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_cm360__campaign") }}

    ),
{% endif %}

{% if var('include_google_dv360', false) %}
    google_dv360 AS (

        SELECT

            '1' AS granularity,
            -- Advertisers
            campaign_id,
            campaign_name,
            campaign_name_harmonised,
            campaign_status,
            campaign_start_date,
            campaign_end_date,
            CAST(NULL AS DATE) AS campaign_created_date,
            CAST(NULL AS STRING) AS campaign_type,
            CAST(NULL AS STRING) AS campaign_category,
            campaign_budget,
            CAST(NULL AS STRING) AS campaign_currency,
            CAST(NULL AS STRING) AS campaign_external_id,
            campaign_partner_id,
            campaign_partner_name,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type_harmonised,
            campaign_goal_type,
            CAST(NULL AS STRING) AS campaign_cost_type,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_excluded,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_included,
            CAST(NULL AS STRING) AS campaign_label,
            CAST(NULL AS STRING) AS campaign_buying_type,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_dv360__campaign") }}

    ),
{% endif %}

{% if var('include_xandr', false) %}
    xandr AS (

        SELECT

            '1' AS granularity,
            -- Advertisers
            campaign_id,
            campaign_name,
            campaign_name_harmonised,
            CAST(NULL AS STRING) AS campaign_status,
            CAST(NULL AS DATE) AS campaign_start_date,
            CAST(NULL AS DATE) AS campaign_end_date,
            CAST(NULL AS DATE) AS campaign_created_date,
            CAST(NULL AS STRING) AS campaign_type,
            CAST(NULL AS STRING) AS campaign_category,
            CAST(NULL AS NUMERIC) AS campaign_budget,
            CAST(NULL AS STRING) AS campaign_currency,
            CAST(NULL AS STRING) AS campaign_external_id,
            CAST(NULL AS STRING) AS campaign_partner_id,
            CAST(NULL AS STRING) AS campaign_partner_name,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type_harmonised,
            CAST(NULL AS STRING) AS campaign_goal_type,
            CAST(NULL AS STRING) AS campaign_cost_type,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_excluded,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_included,
            CAST(NULL AS STRING) AS campaign_label,
            CAST(NULL AS STRING) AS campaign_buying_type,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_xandr__campaign") }}

    ),
{% endif %}

{% if var('include_google_ads_youtube', false) %}
    google_ads_youtube AS (

        SELECT

            '1' AS granularity,
            -- Advertisers
            campaign_id,
            campaign_name,
            campaign_name_harmonised,
            CAST(NULL AS STRING) AS campaign_status,
            CAST(NULL AS DATE) AS campaign_start_date,
            CAST(NULL AS DATE) AS campaign_end_date,
            CAST(NULL AS DATE) AS campaign_created_date,
            campaign_type,
            CAST(NULL AS STRING) AS campaign_category,
            CAST(NULL AS NUMERIC) AS campaign_budget,
            CAST(NULL AS STRING) AS campaign_currency,
            CAST(NULL AS STRING) AS campaign_external_id,
            CAST(NULL AS STRING) AS campaign_partner_id,
            CAST(NULL AS STRING) AS campaign_partner_name,
            campaign_bid_strategy_type,
            campaign_bid_strategy_type_harmonised,
            campaign_goal_type,
            CAST(NULL AS STRING) AS campaign_cost_type,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_excluded,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_included,
            CAST(NULL AS STRING) AS campaign_label,
            CAST(NULL AS STRING) AS campaign_buying_type,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_ads_youtube__campaign") }}
        {% if var('include_google_ads', false) %}
        WHERE campaign_id NOT IN (
            SELECT campaign_id
            FROM {{ ref("dim_google_ads__campaign") }}
        )
        {% endif %}

    ),
{% endif %}

{% if var('include_google_dv360_youtube', false) %}
    google_dv360_youtube AS (

        SELECT

            '1' AS granularity,
            -- Campaigns
            campaign_id,
            campaign_name,
            campaign_name_harmonised,
            CAST(NULL AS STRING) AS campaign_status,
            CAST(NULL AS DATE) AS campaign_start_date,
            CAST(NULL AS DATE) AS campaign_end_date,
            CAST(NULL AS DATE) AS campaign_created_date,
            CAST(NULL AS STRING) AS campaign_type,
            CAST(NULL AS STRING) AS campaign_category,
            campaign_budget,
            CAST(NULL AS STRING) AS campaign_currency,
            CAST(NULL AS STRING) AS campaign_external_id,
            campaign_partner_id,
            campaign_partner_name,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type_harmonised,
            CAST(NULL AS STRING) AS campaign_goal_type,
            CAST(NULL AS STRING) AS campaign_cost_type,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_excluded,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_included,
            CAST(NULL AS STRING) AS campaign_label,
            CAST(NULL AS STRING) AS campaign_buying_type,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_dv360_youtube__campaign") }}

    ),
{% endif %}

{% if var('include_criteo', false) %}
    criteo AS (

        SELECT

            '1' AS granularity,
            -- Campaigns
            campaign_id,
            campaign_name,
            campaign_name_harmonised,
            CAST(NULL AS STRING) AS campaign_status,
            CAST(NULL AS DATE) AS campaign_start_date,
            CAST(NULL AS DATE) AS campaign_end_date,
            CAST(NULL AS DATE) AS campaign_created_date,
            CAST(NULL AS STRING) AS campaign_type,
            CAST(NULL AS STRING) AS campaign_category,
            CAST(NULL AS NUMERIC) AS campaign_budget,
            CAST(NULL AS STRING) AS campaign_currency,
            CAST(NULL AS STRING) AS campaign_external_id,
            CAST(NULL AS STRING) AS campaign_partner_id,
            CAST(NULL AS STRING) AS campaign_partner_name,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type_harmonised,
            CAST(NULL AS STRING) AS campaign_goal_type,
            CAST(NULL AS STRING) AS campaign_cost_type,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_excluded,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_included,
            CAST(NULL AS STRING) AS campaign_label,
            CAST(NULL AS STRING) AS campaign_buying_type,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_criteo__campaign") }}

    ),
{% endif %}

{% if var('include_line_ads', false) %}
    line_ads AS (

        SELECT

            '1' AS granularity,
            -- Campaigns
            campaign_id,
            campaign_name,
            campaign_name_harmonised,
            CAST(NULL AS STRING) AS campaign_status,
            CAST(NULL AS DATE) AS campaign_start_date,
            CAST(NULL AS DATE) AS campaign_end_date,
            CAST(NULL AS DATE) AS campaign_created_date,
            CAST(NULL AS STRING) AS campaign_type,
            campaign_category,
            CAST(NULL AS NUMERIC) AS campaign_budget,
            CAST(NULL AS STRING) AS campaign_currency,
            CAST(NULL AS STRING) AS campaign_external_id,
            CAST(NULL AS STRING) AS campaign_partner_id,
            CAST(NULL AS STRING) AS campaign_partner_name,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type_harmonised,
            CAST(NULL AS STRING) AS campaign_goal_type,
            CAST(NULL AS STRING) AS campaign_cost_type,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_excluded,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_included,
            CAST(NULL AS STRING) AS campaign_label,
            CAST(NULL AS STRING) AS campaign_buying_type,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_line_ads__campaign") }}

    ),
{% endif %}

{% if var('include_google_sa360', false) %}
    google_sa360 AS (

        SELECT

            '1' AS granularity,
            -- Campaigns
            campaign_id,
            campaign_name,
            campaign_name_harmonised,
            campaign_status,
            campaign_start_date,
            campaign_end_date,
            CAST(NULL AS DATE) AS campaign_created_date,
            campaign_type,
            CAST(NULL AS STRING) AS campaign_category,
            campaign_budget,
            CAST(NULL AS STRING) AS campaign_currency,
            CAST(NULL AS STRING) AS campaign_external_id,
            CAST(NULL AS STRING) AS campaign_partner_id,
            CAST(NULL AS STRING) AS campaign_partner_name,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type_harmonised,
            CAST(NULL AS STRING) AS campaign_goal_type,
            CAST(NULL AS STRING) AS campaign_cost_type,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_excluded,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_included,
            CAST(NULL AS STRING) AS campaign_label,
            CAST(NULL AS STRING) AS campaign_buying_type,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_google_sa360__campaign") }}
        WHERE
            1 = 1
            {{- sa360_site_exclusions(google_ads_table=google_ads_table, microsoft_ads_table=microsoft_ads_table) }}

    ),
{% endif %}

{% if var('include_ttd', false) %}
    ttd AS (

        SELECT

            '1' AS granularity,
            -- Campaigns
            campaign_id,
            campaign_name,
            campaign_name_harmonised,
            CAST(NULL AS STRING) AS campaign_status,
            CAST(NULL AS DATE) AS campaign_start_date,
            CAST(NULL AS DATE) AS campaign_end_date,
            CAST(NULL AS DATE) AS campaign_created_date,
            CAST(NULL AS STRING) AS campaign_type,
            CAST(NULL AS STRING) AS campaign_category,
            CAST(NULL AS NUMERIC) AS campaign_budget,
            CAST(NULL AS STRING) AS campaign_currency,
            CAST(NULL AS STRING) AS campaign_external_id,
            CAST(NULL AS STRING) AS campaign_partner_id,
            CAST(NULL AS STRING) AS campaign_partner_name,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type_harmonised,
            CAST(NULL AS STRING) AS campaign_goal_type,
            CAST(NULL AS STRING) AS campaign_cost_type,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_excluded,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_included,
            CAST(NULL AS STRING) AS campaign_label,
            CAST(NULL AS STRING) AS campaign_buying_type,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_ttd__campaign") }}

    ),
{% endif %}

{% if var('include_flashtalking', false) %}
    flashtalking AS (

        SELECT

            '1' AS granularity,
            -- Campaigns
            campaign_id,
            campaign_name,
            campaign_name_harmonised,
            CAST(NULL AS STRING) AS campaign_status,
            campaign_start_date,
            campaign_end_date,
            CAST(NULL AS DATE) AS campaign_created_date,
            CAST(NULL AS STRING) AS campaign_type,
            CAST(NULL AS STRING) AS campaign_category,
            CAST(NULL AS NUMERIC) AS campaign_budget,
            CAST(NULL AS STRING) AS campaign_currency,
            CAST(NULL AS STRING) AS campaign_external_id,
            CAST(NULL AS STRING) AS campaign_partner_id,
            CAST(NULL AS STRING) AS campaign_partner_name,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type_harmonised,
            CAST(NULL AS STRING) AS campaign_goal_type,
            CAST(NULL AS STRING) AS campaign_cost_type,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_excluded,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_included,
            CAST(NULL AS STRING) AS campaign_label,
            CAST(NULL AS STRING) AS campaign_buying_type,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_flashtalking__campaign") }}

    ),
{% endif %}

{% if var('include_twitter_ads', false) %}
    twitter_ads AS (

        SELECT

            '1' AS granularity,
            -- Advertisers
            campaign_id,
            campaign_name,
            campaign_name_harmonised,
            CAST(NULL AS STRING) AS campaign_status,
            CAST(NULL AS DATE) AS campaign_start_date,
            CAST(NULL AS DATE) AS campaign_end_date,
            CAST(NULL AS DATE) AS campaign_created_date,
            CAST(NULL AS STRING) AS campaign_type,
            campaign_category,
            campaign_budget,
            CAST(NULL AS STRING) AS campaign_currency,
            CAST(NULL AS STRING) AS campaign_external_id,
            CAST(NULL AS STRING) AS campaign_partner_id,
            CAST(NULL AS STRING) AS campaign_partner_name,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type_harmonised,
            CAST(NULL AS STRING) AS campaign_goal_type,
            CAST(NULL AS STRING) AS campaign_cost_type,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_excluded,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_included,
            CAST(NULL AS STRING) AS campaign_label,
            CAST(NULL AS STRING) AS campaign_buying_type,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_twitter_ads__campaign") }}

    ),
{% endif %}

{% if var('include_teads', false) %}
    teads AS (

        SELECT

            '1' AS granularity,
            -- Campaigns
            campaign_id,
            campaign_name,
            campaign_name_harmonised,
            CAST(NULL AS STRING) AS campaign_status,
            CAST(NULL AS DATE) AS campaign_start_date,
            CAST(NULL AS DATE) AS campaign_end_date,
            CAST(NULL AS DATE) AS campaign_created_date,
            CAST(NULL AS STRING) AS campaign_type,
            CAST(NULL AS STRING) AS campaign_category,
            CAST(NULL AS NUMERIC) AS campaign_budget,
            campaign_currency,
            CAST(NULL AS STRING) AS campaign_external_id,
            CAST(NULL AS STRING) AS campaign_partner_id,
            CAST(NULL AS STRING) AS campaign_partner_name,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type_harmonised,
            CAST(NULL AS STRING) AS campaign_goal_type,
            CAST(NULL AS STRING) AS campaign_cost_type,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_excluded,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_included,
            CAST(NULL AS STRING) AS campaign_label,
            CAST(NULL AS STRING) AS campaign_buying_type,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_teads__campaign") }}

    ),
{% endif %}

{% if var('include_reddit', false) %}
    reddit AS (

        SELECT

            '1' AS granularity,
            -- Campaigns
            campaign_id,
            campaign_name,
            campaign_name_harmonised,
            CAST(NULL AS STRING) AS campaign_status,
            CAST(NULL AS DATE) AS campaign_start_date,
            CAST(NULL AS DATE) AS campaign_end_date,
            CAST(NULL AS DATE) AS campaign_created_date,
            CAST(NULL AS STRING) AS campaign_type,
            campaign_category,
            CAST(NULL AS NUMERIC) AS campaign_budget,
            CAST(NULL AS STRING) AS campaign_currency,
            CAST(NULL AS STRING) AS campaign_external_id,
            CAST(NULL AS STRING) AS campaign_partner_id,
            CAST(NULL AS STRING) AS campaign_partner_name,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type_harmonised,
            CAST(NULL AS STRING) AS campaign_goal_type,
            CAST(NULL AS STRING) AS campaign_cost_type,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_excluded,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_included,
            CAST(NULL AS STRING) AS campaign_label,
            CAST(NULL AS STRING) AS campaign_buying_type,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_reddit__campaign") }}

    ),
{% endif %}

{% if var('include_gemius', false) %}
    gemius AS (

        SELECT

            '1' AS granularity,
            -- Campaigns
            campaign_id,
            campaign_name,
            campaign_name_harmonised,
            CAST(NULL AS STRING) AS campaign_status,
            CAST(NULL AS DATE) AS campaign_start_date,
            CAST(NULL AS DATE) AS campaign_end_date,
            CAST(NULL AS DATE) AS campaign_created_date,
            CAST(NULL AS STRING) AS campaign_type,
            CAST(NULL AS STRING) AS campaign_category,
            CAST(NULL AS NUMERIC) AS campaign_budget,
            CAST(NULL AS STRING) AS campaign_currency,
            CAST(NULL AS STRING) AS campaign_external_id,
            CAST(NULL AS STRING) AS campaign_partner_id,
            CAST(NULL AS STRING) AS campaign_partner_name,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type_harmonised,
            CAST(NULL AS STRING) AS campaign_goal_type,
            CAST(NULL AS STRING) AS campaign_cost_type,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_excluded,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_included,
            CAST(NULL AS STRING) AS campaign_label,
            CAST(NULL AS STRING) AS campaign_buying_type,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_gemius__campaign") }}

    ),
{% endif %}

{% if var('include_site_serve', false) %}
    site_serve AS (

        SELECT

            '2' AS granularity,
            -- Campaigns
            campaign_id,
            campaign_name,
            campaign_name AS campaign_name_harmonised,
            CAST(NULL AS STRING) AS campaign_status,
            CAST(NULL AS DATE) AS campaign_start_date,
            CAST(NULL AS DATE) AS campaign_end_date,
            CAST(NULL AS DATE) AS campaign_created_date,
            CAST(NULL AS STRING) AS campaign_type,
            CAST(NULL AS STRING) AS campaign_category,
            CAST(NULL AS NUMERIC) AS campaign_budget,
            CAST(NULL AS STRING) AS campaign_currency,
            CAST(NULL AS STRING) AS campaign_external_id,
            CAST(NULL AS STRING) AS campaign_partner_id,
            CAST(NULL AS STRING) AS campaign_partner_name,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type,
            CAST(NULL AS STRING) AS campaign_bid_strategy_type_harmonised,
            CAST(NULL AS STRING) AS campaign_goal_type,
            CAST(NULL AS STRING) AS campaign_cost_type,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_excluded,
            CAST(NULL AS STRING) AS campaign_targeting_criteria_included,
            CAST(NULL AS STRING) AS campaign_label,
            CAST(NULL AS STRING) AS campaign_buying_type,

            -- Metadata
            insertion_timestamp

        FROM {{ ref("dim_site_serve__campaign") }}

    ),
{% endif %}

unioned AS (

    {{ union_ctes(ctes = enabled_packages) }}

),

default_record AS (
    SELECT
        granularity,
        campaign_id,
        campaign_name,
        campaign_name_harmonised,
        campaign_status,
        campaign_start_date,
        campaign_end_date,
        campaign_created_date,
        campaign_type,
        campaign_category,
        campaign_budget,
        campaign_currency,
        campaign_external_id,
        campaign_partner_id,
        campaign_partner_name,
        campaign_bid_strategy_type,
        campaign_bid_strategy_type_harmonised,
        campaign_goal_type,
        campaign_cost_type,
        campaign_targeting_criteria_excluded,
        campaign_targeting_criteria_included,
        campaign_label,
        campaign_buying_type,
        insertion_timestamp
    FROM unioned
    UNION ALL
    SELECT
        'N/A' AS granularity,
        'N/A' AS campaign_id,
        'N/A' AS campaign_name,
        'N/A' AS campaign_name_harmonised,
        'N/A' AS campaign_status,
        '1900-01-01' AS campaign_start_date,
        '9999-12-31' AS campaign_end_date,
        '1900-01-01' AS campaign_created_date,
        'N/A' AS campaign_type,
        'N/A' AS campaign_category,
        0 AS campaign_budget,
        'N/A' AS campaign_currency,
        'N/A' AS campaign_external_id,
        'N/A' AS campaign_partner_id,
        'N/A' AS campaign_partner_name,
        'N/A' AS campaign_bid_strategy_type,
        'N/A' AS campaign_bid_strategy_type_harmonised,
        'N/A' AS campaign_goal_type,
        'N/A' AS campaign_cost_type,
        'N/A' AS campaign_targeting_criteria_excluded,
        'N/A' AS campaign_targeting_criteria_included,
        'N/A' AS campaign_label,
        'N/A' AS campaign_buying_type,
        CURRENT_TIMESTAMP() AS insertion_timestamp
),

dedup AS (
    SELECT
        * EXCEPT (insertion_timestamp),
        ROW_NUMBER() OVER (
            PARTITION BY campaign_id
            ORDER BY granularity ASC, insertion_timestamp DESC   -- Prioritise all platforms over SSI.
        ) AS row_num
    FROM default_record
    QUALIFY row_num = 1
)

SELECT
    * EXCEPT (row_num, granularity),
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM dedup
