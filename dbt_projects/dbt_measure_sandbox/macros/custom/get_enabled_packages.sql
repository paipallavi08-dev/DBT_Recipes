{% macro get_enabled_packages(platforms) %}

{% set enabled_packages = [] %}

{% for package in platforms %}
    {% if var('include_' ~ package, True) %}
        {{ enabled_packages.append(package) }}
    {% endif %}
{% endfor %}

{{ return(enabled_packages) }}

{% endmacro %}
