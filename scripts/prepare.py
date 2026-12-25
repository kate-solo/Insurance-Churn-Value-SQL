"""Reads the publisher's CSV once and keeps only the columns this project uses.
Dates of birth and driving licence become an age group and are then dropped. Columns that describe a later moment
(vehicle value in 2019, seniority, claims history, maximum policies) are left out so that they cannot leak into the analysis."""
import glob, os
import duckdb

source = glob.glob("data/raw/**/Motor vehicle insurance data.csv", recursive=True)[0].replace("'", "''")
duckdb.sql(f"""copy (
    select ID as policy_id, Date_start_contract as contract_start, Date_last_renewal as year_start, Date_next_renewal as year_end,
        case when date_diff('year', Date_birth, Date_last_renewal) < 30 then 'under 30'
             when date_diff('year', Date_birth, Date_last_renewal) < 45 then '30-44'
             when date_diff('year', Date_birth, Date_last_renewal) < 60 then '45-59' else '60 and over' end as age_group,
        Distribution_channel as channel_code, Payment as payment_code, Type_risk as vehicle_code, Area as area_code,
        Lapse as policies_cancelled, Date_lapse as ended_on, Premium as premium, Cost_claims_year as claims_cost, N_claims_year as claims
    from read_csv('{source}', delim = ';', header = true, dateformat = '%d/%m/%Y', nullstr = ['', 'NA'], sample_size = -1)
    order by policy_id, year_start
) to 'data/raw/policies.parquet' (format parquet, compression zstd)""")
print(duckdb.sql("select count(*) as rows, count(distinct policy_id) as policies from 'data/raw/policies.parquet'").fetchall(), os.path.getsize("data/raw/policies.parquet"))
