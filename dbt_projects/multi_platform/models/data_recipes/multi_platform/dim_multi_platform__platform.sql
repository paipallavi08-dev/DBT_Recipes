{{ dbt_measure_utils.standardised_materialisation_config(type = 'table') }}

{{
    config(
        schema = "analytics",
        tags = ["analytics", "multi_platform"]
    )
}}

WITH

platform_data AS (
    SELECT *
    FROM UNNEST(
        [
            STRUCT("Adform" AS platform, "Ad Server" AS medium),
            STRUCT("Adglow" AS platform, "Paid Social" AS medium),
            STRUCT("Adjust" AS platform, "Programmatic" AS medium),
            STRUCT("Amazon DSP" AS platform, "Programmatic" AS medium),
            STRUCT("Apple Search Ads" AS platform, "Paid Search" AS medium),
            STRUCT("Criteo" AS platform, "Programmatic" AS medium),
            STRUCT("Meta Ads" AS platform, "Paid Social" AS medium),
            STRUCT("Flashtalking" AS platform, "Ad Server" AS medium),
            STRUCT("Google Ads" AS platform, "Paid Search" AS medium),
            STRUCT("YouTube Google Ads" AS platform, "Video" AS medium),
            STRUCT("Google CM360" AS platform, "Ad Server" AS medium),
            STRUCT("Google DV360" AS platform, "Programmatic" AS medium),
            STRUCT("YouTube DV360" AS platform, "Video" AS medium),
            STRUCT("Google SA360" AS platform, "Paid Search" AS medium),
            STRUCT("Line Ads" AS platform, "Programmatic" AS medium),
            STRUCT("LinkedIn" AS platform, "Paid Social" AS medium),
            STRUCT("Microsoft Ads" AS platform, "Paid Search" AS medium),
            STRUCT("Pinterest" AS platform, "Paid Social" AS medium),
            STRUCT("Reddit" AS platform, "Paid Social" AS medium),
            STRUCT("Site Serve" AS platform, "Ad Server" AS medium),
            STRUCT("Sklik" AS platform, "Paid Search" AS medium),
            STRUCT("Snapchat" AS platform, "Paid Social" AS medium),
            STRUCT("Teads" AS platform, "Programmatic" AS medium),
            STRUCT("TikTok" AS platform, "Paid Social" AS medium),
            STRUCT("The Trade Desk" AS platform, "Programmatic" AS medium),
            STRUCT("X" AS platform, "Paid Social" AS medium),
            STRUCT("Xandr" AS platform, "Programmatic" AS medium),
            STRUCT("IAS" AS platform, "Ad Verification" AS medium),
            STRUCT("Double Verify" AS platform, "Ad Verification" AS medium),
            STRUCT("Gemius" AS platform, "Ad Server" AS medium)
        ]
    ) AS platform_medium
)

SELECT
    {{ dbt_measure_utils.generate_surrogate_key(['platform']) }} AS platform_id,
    platform,
    medium,
    CURRENT_TIMESTAMP() AS insertion_timestamp
FROM platform_data
