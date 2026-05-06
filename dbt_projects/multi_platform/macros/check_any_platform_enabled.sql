{% macro check_any_platform_enabled(platforms, mode='any') %}
  {% if mode == 'all' %}
    {% set enable = true %}
  {% else %}
    {% set enable = false %}
  {% endif %}
  {% for platform in platforms %}
    {% set is_enabled = var('include_' ~ platform, false) %}
    {% if mode == 'any' and is_enabled %}
      {% set enable = true %}
      {{ return(enable | as_bool) }}
    {% elif mode == 'all' and not is_enabled %}
      {% set enable = false %}
      {{ return(enable | as_bool) }}
    {% endif %}
  {% endfor %}
  {{ return(enable | as_bool) }}
{% endmacro %}
