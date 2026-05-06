{% test video_thruplay_aggregation (model, column_name, staging_model, join_keys) %}

    WITH filtered_stg AS (
        SELECT
            -- Select all natural key columns that will be used for joining
            {% for key in join_keys -%}
            {{ key }},
            {% endfor %}
            -- Aggregate the metric, filtering only 'default' attribution window records
            SUM(CASE WHEN action_attribution_window = 'default' THEN video_thruplay ELSE 0 END) as default_video_plays
        FROM {{ staging_model }}
        -- Group by natural keys to collapse multiple attribution windows into one row
        GROUP BY
            {% for key in join_keys -%}
            {{ key }}{{ "," if not loop.last }}
            {% endfor %}
    )

    SELECT dwh.video_thruplay
    FROM {{ model }} as dwh
    -- Join on all natural key columns (not surrogate key)
    JOIN filtered_stg as stg
        ON {% for key in join_keys -%}
        dwh.{{ key }} = stg.{{ key }}{{ " AND" if not loop.last }}
        {% endfor %}
    WHERE dwh.video_thruplay != stg.default_video_plays

{% endtest %}
