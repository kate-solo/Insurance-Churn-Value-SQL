"""Small extract for the automated tests: 1 in 30 policies, renumbered."""
import duckdb
duckdb.sql("""copy (select dense_rank() over (order by md5(policy_id::varchar)) as policy_id, * exclude (policy_id) from 'data/raw/policies.parquet'
    where md5_number_lower(policy_id::varchar) % 30 = 0 order by 1, year_start) to 'data/sample/policies.parquet' (format parquet, compression zstd)""")
print(duckdb.sql("select count(*), count(distinct policy_id) from 'data/sample/policies.parquet'").fetchall())
