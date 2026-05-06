{%- macro generate_conversions (conversion_type) -%}

    (SELECT STRUCT(
            '{{ conversion_type }}' AS conversion_name,
            '{{ conversion_type }}' AS conversion_category,
            {{ conversion_type }}_conversions AS conversions,
            post_click_{{ conversion_type }}_conversions AS post_click_conversions,
            post_impression_{{ conversion_type }}_conversions AS post_impression_conversions
        )
    )

{%- endmacro -%}
