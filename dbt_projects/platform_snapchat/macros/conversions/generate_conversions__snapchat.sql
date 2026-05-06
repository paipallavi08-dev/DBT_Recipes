{%- macro generate_conversions__snapchat (conversion_type) -%}

    (SELECT STRUCT(
            '{{ conversion_type }}' AS conversion_name,
            '{{ conversion_type }}' AS conversion_category,
            conversion_{{ conversion_type | lower }} AS conversions,
            conversion_{{ conversion_type | lower }}_view AS post_impression_conversions,
            conversion_{{ conversion_type | lower }}_swipe_up AS post_click_conversions
        )
    )

{%- endmacro -%}
