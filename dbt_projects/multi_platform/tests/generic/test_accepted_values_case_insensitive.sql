{% test accepted_values_case_insensitive (model, column_name, accepted_values) %}

    SELECT {{ column_name }}
    FROM {{ model }}
    WHERE UPPER({{ column_name }}) NOT IN (
      {% for value in accepted_values %}
          UPPER('{{ value }}')
          {% if not loop.last %},{% endif %}
      {% endfor %}
  )

{% endtest %}
