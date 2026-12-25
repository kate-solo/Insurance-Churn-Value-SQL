#!/bin/bash
# Breaks the data in three ways and expects a different dbt test to catch each one.
set -uo pipefail
cd "$(dirname "$0")/.."; mkdir -p logs; status=0
try() {  # name, test that must fail, query that returns the broken table
  mkdir -p data/broken
  python -c "import duckdb, sys; duckdb.sql('copy (' + sys.argv[1] + ') to \'data/broken/policies.parquet\' (format parquet)')" "$3"
  CHURN_DB=broken.duckdb dbt build --profiles-dir . --vars '{data_dir: data/broken}' > logs/negative_control.log 2>&1
  if grep "Failed test" logs/negative_control.log | grep -q "$2"; then echo "GOOD: $1 -> caught by $2"; else echo "BAD: $1 was not caught by $2"; status=1; fi
  rm -rf data/broken broken.duckdb
}
t="from 'data/raw/policies.parquet'"
try "200 rows counted twice" one_row_per_policy_and_year "select * $t union all (select * $t limit 200)"
try "end dates moved back by a year" never_started_years_have_no_claims "select * replace (ended_on - interval 1 year as ended_on) $t"
try "one policy in fifty lost" row_count_matches_paper "select * $t where policy_id % 50 <> 0"
exit $status
