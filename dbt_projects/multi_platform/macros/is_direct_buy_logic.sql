{% macro is_direct_buy_logic(medium, site_name) %}
    CASE
        WHEN LOWER({{ medium }}) = 'ad server' THEN
            CASE
                WHEN
                        LOWER({{ site_name }}) NOT LIKE '%adform%'
                    AND LOWER({{ site_name }}) NOT LIKE '%amazon%'
                    AND LOWER({{ site_name }}) NOT LIKE '%criteo%'
                    AND LOWER({{ site_name }}) NOT LIKE '%criteo%'
                    AND LOWER({{ site_name }}) NOT LIKE '%dbm%'
                    AND LOWER({{ site_name }}) NOT LIKE '%dv360%'
                    AND LOWER({{ site_name }}) NOT LIKE '%facebook%'
                    AND LOWER({{ site_name }}) NOT LIKE '%flashtalking%'
                    AND LOWER({{ site_name }}) NOT LIKE '%google%'
                    AND LOWER({{ site_name }}) NOT LIKE '%gsp%'
                    AND LOWER({{ site_name }}) NOT LIKE '%instagram%'
                    AND LOWER({{ site_name }}) NOT LIKE '%linkedin%'
                    AND LOWER({{ site_name }}) NOT LIKE '%netflix%'
                    AND LOWER({{ site_name }}) NOT LIKE '%pbu%'
                    AND LOWER({{ site_name }}) NOT LIKE '%pinterest%'
                    AND LOWER({{ site_name }}) NOT LIKE '%programmatic%'
                    AND LOWER({{ site_name }}) NOT LIKE '%snapchat%'
                    AND LOWER({{ site_name }}) NOT LIKE '%snapchat%'
                    AND LOWER({{ site_name }}) NOT LIKE '%teads%'
                    AND LOWER({{ site_name }}) NOT LIKE '%the trade desk%'
                    AND LOWER({{ site_name }}) NOT LIKE '%tiktok%'
                    AND LOWER({{ site_name }}) NOT LIKE '%ttd%'
                    AND LOWER({{ site_name }}) NOT LIKE '%twitter%'
                    AND LOWER({{ site_name }}) NOT LIKE '%xandr%'
                    AND LOWER({{ site_name }}) NOT LIKE '%you tube%'
                    AND LOWER({{ site_name }}) NOT LIKE '%youtube%'
                    AND LOWER({{ site_name }}) NOT LIKE '%zemanta%'
                THEN True
                ELSE False
            END
        ELSE NULL
    END
{% endmacro %}
