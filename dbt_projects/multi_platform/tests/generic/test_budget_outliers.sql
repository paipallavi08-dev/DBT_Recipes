{% test campaign_budget_outliers (model, column_name) %}

    -- CTE 1: Calculate advertiser-level budget metrics
    -- This prepares the base dataset with both campaign-level and advertiser-level data
    WITH advertiser_budgets AS (
    SELECT
        advert.advertiser_id as advertiser_id,
        camp.campaign_id as campaign_identifier,
        camp.campaign_budget AS current_campaign_budget,
        -- Calculate the average budget across ALL campaigns for this advertiser
        -- Only consider positive budgets for the average calculation
        AVG(CASE WHEN camp.campaign_budget > 0 THEN camp.campaign_budget END) OVER (PARTITION BY advert.advertiser_id) AS advertiser_avg_budget,
        -- Count how many total campaigns with budget this advertiser has
        -- Only consider positive budgets for the count
        COUNT(CASE WHEN camp.campaign_budget > 0 THEN 1 END) OVER (PARTITION BY advert.advertiser_id) AS advertiser_campaign_count

    FROM {{ model }} as camp
    JOIN {{ ref('dim_multi_platform__entity_hierarchy') }} as entity
        ON camp.campaign_id = entity.campaign_id
    JOIN {{ ref('dim_multi_platform__advertiser') }} as advert
        ON entity.advertiser_id = advert.advertiser_id
    ),

    -- CTE 2: Filter for anomalous campaigns
    -- Identifies campaigns that significantly exceed their advertiser's average budget
    anomalies AS (
    SELECT
        advertiser_id,
        campaign_identifier,
        current_campaign_budget,
        advertiser_avg_budget,
        advertiser_campaign_count,
        -- Calculate absolute difference from average (in currency units)
        (current_campaign_budget - advertiser_avg_budget) AS budget_difference,
        -- Calculate ratio to understand relative magnitude (e.g., 5.0 = 5x average)
        (current_campaign_budget / advertiser_avg_budget) AS budget_ratio
    FROM advertiser_budgets
    WHERE
        -- Only consider advertisers with sufficient campaign history (3+ campaigns)
        advertiser_campaign_count >= 3
        -- Flag campaigns that are 3x or more than the advertiser's average budget
        -- This is the anomaly threshold
        AND current_campaign_budget > advertiser_avg_budget * 3.0
        AND current_campaign_budget > 0
        AND advertiser_avg_budget IS NOT NULL
        -- Avoid division by zero errors in budget_ratio calculation
        AND advertiser_avg_budget != 0
    )

    -- EXPECTED RESULT: This test should return 0 rows if all campaigns have normal budgets
    --                  Any rows returned indicate potential data quality issues or
    --                  campaigns that need review
    SELECT
    advertiser_id,
    campaign_identifier,
    current_campaign_budget,
    advertiser_avg_budget,
    advertiser_campaign_count,
    budget_difference,
    budget_ratio
    FROM anomalies

{% endtest %}
