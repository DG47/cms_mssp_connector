{#-
    True when two settlement figures differ by more than float rounding:
    by more than one part in a billion of the larger, or of 1 when both are
    smaller. The workbook stores doubles and the pipeline keeps up to
    seventeen significant digits, so an identity CMS's footnotes state holds
    well inside that. NULL (not compared) when either side is NULL.

    Both sides go through to_double: on DuckDB dbt.type_float() is the 4-byte
    REAL, whose seven or so significant digits hide a difference of 8 in
    139,200,000 and can put two doubles 2^-50 apart a whole REAL step apart.
-#}

{%- macro settlement_values_differ(left, right) -%}
    abs({{ to_double(left) }} - {{ to_double(right) }})
        > 1e-9 * greatest(
            1.0,
            abs({{ to_double(left) }}),
            abs({{ to_double(right) }})
        )
{%- endmacro -%}
