{{
    config(
        tags = ["data_quality_test", "google_dv360", "google_dv360_youtube"],
        enabled = var('include_google_dv360', false) and var('include_google_dv360_youtube', false),
        severity = 'warn'
    )
}}

/*
This test verifies that TrueView video impressions are correctly tracked across DV360 and YouTube.
It compares impression counts between:
1. DV360 ad-level data (where creative_id = 'Unknown' indicates TrueView campaigns)
2. YouTube video-level data (which should contain the same TrueView impressions)

The test will warn if there are discrepancies in impression counts between these sources.
This helps ensure that TrueView campaigns are properly tracked in both platforms.

A tolerance of 0.5% is allowed to account for minor differences in reporting between platforms.
*/

WITH dv360_impressions AS (
    -- Get TrueView impressions from DV360
    -- Filtering for creative_id = 'Unknown' identifies TrueView campaigns
    -- This is because TrueView campaigns don't have traditional creatives in DV360
    SELECT 
        campaign_id,
        event_date,
        SUM(impressions) AS dv360_impressions
    FROM {{ ref('fct_google_dv360__ad') }}
    WHERE creative_id = 'Unknown'
    GROUP BY campaign_id, event_date
),

trueview_impressions AS (
    -- Get TrueView impressions from YouTube
    -- This table contains video-level metrics for TrueView campaigns
    -- Should match DV360 impressions when aggregated at campaign level
    SELECT 
        campaign_id,
        event_date,
        SUM(impressions) AS trueview_impressions
    FROM {{ ref('fct_google_dv360_youtube__adgroup') }}
    GROUP BY campaign_id, event_date
),

impression_comparison AS (
    -- Compare impressions between DV360 and YouTube
    -- Uses FULL OUTER JOIN to catch records that exist in either source
    -- COALESCE handles NULL values from the join
    -- Calculates absolute difference and percentage difference between impression counts
    SELECT 
        COALESCE(dv360_impressions.campaign_id, trueview_impressions.campaign_id) AS campaign_id,
        COALESCE(dv360_impressions.event_date, trueview_impressions.event_date) AS event_date,
        COALESCE(dv360_impressions.dv360_impressions, 0) AS dv360_impressions,
        COALESCE(trueview_impressions.trueview_impressions, 0) AS trueview_impressions,
        ABS(COALESCE(dv360_impressions.dv360_impressions, 0) - COALESCE(trueview_impressions.trueview_impressions, 0)) AS impression_difference,
        ABS(COALESCE(dv360_impressions.dv360_impressions, 0) - COALESCE(trueview_impressions.trueview_impressions, 0)) / 
            NULLIF(GREATEST(COALESCE(dv360_impressions.dv360_impressions, 0), COALESCE(trueview_impressions.trueview_impressions, 0)), 0) * 100 AS percentage_difference
    FROM dv360_impressions
    FULL OUTER JOIN trueview_impressions
        ON dv360_impressions.campaign_id = trueview_impressions.campaign_id
        AND dv360_impressions.event_date = trueview_impressions.event_date
)

-- Return only records where impression counts differ by more than 0.5%
-- This helps identify significant discrepancies in TrueView campaign tracking
SELECT 
    campaign_id,
    event_date,
    dv360_impressions,
    trueview_impressions,
    impression_difference,
    percentage_difference
FROM impression_comparison
WHERE percentage_difference > 0.5
