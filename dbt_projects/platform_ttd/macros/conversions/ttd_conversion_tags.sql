{% macro ttd_conversion_tag_query(conversion_type) %}
    SELECT 
        CONCAT("Tag" , '{{ conversion_type }}') AS conversion_name,
        advertiser_id,
        campaign_id, 
        creative_id, 
        media_buy_id,
        currency, 
        event_date, 
        CAST(click_conversions_{{ conversion_type}} AS NUMERIC) AS post_click_conversions,
        CAST(view_conversions_{{ conversion_type }} AS NUMERIC) AS post_impression_conversions,
        CAST(conversions_{{ conversion_type }} AS NUMERIC) AS conversions,
        insertion_timestamp

    FROM staged_ttd_ads
{% endmacro %}
