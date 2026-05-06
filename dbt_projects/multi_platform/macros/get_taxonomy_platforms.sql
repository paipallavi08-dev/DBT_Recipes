{% macro get_taxonomy_platforms() %}

    {% set taxonomy_platforms = [
        'facebook_ads',
        'google_ads',
        'google_cm360',
        'google_dv360',
        'google_sa360',
        'linkedin',
        'microsoft_ads',
        'sklik',
        'snapchat',
        'teads',
        'tiktok',
        'gemius'
    ] %}
    
    {{ return(taxonomy_platforms) }}

{% endmacro %}
