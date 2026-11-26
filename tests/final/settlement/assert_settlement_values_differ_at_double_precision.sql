{#-
    Fails when settlement_values_differ does not compare at the tolerance it
    states: one part in a billion of the larger figure, or of 1 when both are
    smaller.

    The cases sit where a single-precision comparison gets it wrong (a REAL
    keeps about seven significant digits). A total benchmark off by 8 in
    139,200,000 and a ratio off by 5e-8 differ by more than one part in a
    billion, yet round to the same REAL. Two doubles 2^-50 apart, either side
    of a REAL rounding boundary, round to two REALs a whole REAL step apart,
    yet agree to float rounding.
-#}

with cases as (

    select 'total off by 8 in 139,200,000'  as CASE_NAME,
           {{ to_double('139200000.0') }}  as LEFT_VALUE,
           {{ to_double('139200008.0') }}  as RIGHT_VALUE,
           true                            as EXPECTED_TO_DIFFER
    union all
    select 'ratio off by 5e-8',
           {{ to_double('1.0') }},
           {{ to_double('1.00000005') }},
           true
    union all
    select 'total off by 0.1 in 139,200,000',
           {{ to_double('139200000.0') }},
           {{ to_double('139200000.1') }},
           false
    union all
    select 'doubles 2^-50 apart across a REAL rounding boundary',
           {{ to_double('1.0000000596046448') }},
           {{ to_double('1.0000000596046457') }},
           false

)

select *
from cases
where ({{ settlement_values_differ('LEFT_VALUE', 'RIGHT_VALUE') }}) <> EXPECTED_TO_DIFFER
