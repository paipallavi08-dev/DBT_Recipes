{%- macro generate_conversions__pinterest (conversion_type) -%}

    (SELECT STRUCT(
            '{{ conversion_type }}' AS conversion_name,
            '{{ conversion_type }}' AS conversion_category,
            post_click_{{ conversion_type | lower }}_conversions AS post_click_conversions,
            post_impression_{{ conversion_type | lower }}_conversions AS post_view_conversions,
            post_click_{{ conversion_type | lower }}_revenue AS post_click_revenue,
            post_impression_{{ conversion_type | lower }}_revenue AS post_view_revenue
        )
    )

{%- endmacro -%}
