{%- macro generate_conversions_only__snapchat (conversion_type) -%}

    (SELECT STRUCT(
            '{{ conversion_type }}' AS conversion_name,
            '{{ conversion_type }}' AS conversion_category,
            conversion_{{ conversion_type | lower }} AS conversions
        )
    )

{%- endmacro -%}
