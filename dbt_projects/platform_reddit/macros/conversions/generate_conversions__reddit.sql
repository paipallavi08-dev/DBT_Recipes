{%- macro generate_conversions__reddit (conversion_type) -%}

    (SELECT STRUCT(
            '{{ conversion_type }}' AS conversion_name,
            '{{ conversion_type }}' AS conversion_category,
            {{ conversion_type | lower }}_conversions AS conversions
        )
    )

{%- endmacro -%}
