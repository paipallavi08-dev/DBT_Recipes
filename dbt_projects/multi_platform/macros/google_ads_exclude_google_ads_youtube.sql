{%- macro google_ads_exclude_google_ads_youtube() -%}

    {%- if var('include_google_ads_youtube', false) -%}

        AND NOT EXISTS (
            SELECT 1
            FROM {{ ref("fct_google_ads_youtube__ad_video") }} AS google_ads_youtube
            WHERE 1 = 1
            AND google_ads.event_date = google_ads_youtube.event_date
            AND google_ads.advertiser_id = google_ads_youtube.advertiser_id
            AND google_ads.campaign_id = google_ads_youtube.campaign_id
            AND google_ads.media_buy_id = google_ads_youtube.media_buy_id
            AND google_ads.creative_id = google_ads_youtube.creative_id
        )

    {% endif -%}

{%- endmacro -%}
