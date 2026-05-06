{% macro generate_entity_hierarchy_id (
    advertiser_id_column = 'advertiser_id',
    campaign_id_column = 'campaign_id', 
    media_buy_id_column = 'media_buy_id',
    creative_id_column = 'creative_id'
) -%}

    {{ dbt_measure_utils.generate_surrogate_key([
            advertiser_id_column,
            campaign_id_column,
            media_buy_id_column,
            creative_id_column
    ]) }}

{%- endmacro %}
