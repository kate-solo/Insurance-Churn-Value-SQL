-- One row per day, for renewal dates.
select d::date as date, year(d) as year, quarter(d) as quarter, month(d) as month_no, strftime(d, '%b') as month_name
from generate_series(date '2015-01-01', date '2019-12-31', interval 1 day) as g(d)
