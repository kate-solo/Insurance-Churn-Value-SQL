{{ config(tags=['full_data']) }}
select * from {{ ref('check_against_paper') }} where rows_here <> rows_published
