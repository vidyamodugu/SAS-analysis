/* Adapted from Tax_contribution.sas (vidyamodugu/SAS-analysis).
 *
 * The original script reads three tables from a "p" libname
 * (p.tax_2015, p.usa_population, p.percentage) that live on the
 * author's local SAS session and aren't shipped in the repo. This
 * bundle substitutes small mock tables with the same column shapes
 * (area_name / Totaltaxes, area_name / census_2015, area_name /
 * year / property_percentage) so the same three PROC SQL steps —
 * a computed percent-of-total, a MAX-by-group lookup via HAVING,
 * and a second MAX-by-group lookup — run unmodified against them.
 */

libname p "%sysfunc(pathname(work))";

data p.tax_2015;
  length area_name $12;
  input area_name $ Totaltaxes;
  datalines;
Harris     185400000
Dallas     142300000
Travis      98700000
Bexar       87200000
Tarrant     76900000
El_Paso     45300000
Collin      61200000
Denton      52800000
;
run;

data p.usa_population;
  length area_name $12;
  input area_name $ census_2015;
  datalines;
Harris     4538000
Dallas     2553000
Travis     1176000
Bexar      1897000
Tarrant    2018000
El_Paso    839000
Collin     920000
Denton     787000
;
run;

data p.percentage;
  length area_name $12;
  input area_name $ year property_percentage;
  datalines;
Harris     2014 41.2
Harris     2015 43.6
Dallas     2014 38.9
Dallas     2015 40.1
Travis     2014 35.5
Travis     2015 37.8
Bexar      2014 33.0
Bexar      2015 34.7
;
run;

proc sql;
create table p.contribution as
select area_name,(Totaltaxes/916488050*100) as contribution
from p.tax_2015
order by contribution ;
quit;
proc sql;
create table max_population
 (area_name char, maxpopulation num format=20.);
 quit;

proc sql;
insert into max_population
select area_name, max(distinct(census_2015)) as maxpopulation format=20.
from p.usa_population
having census_2015 = max(census_2015)

;

quit;

proc sql;
create table p.p_max
(area_name char,year num, property_max num format=20.);

quit;

proc sql;
insert into p.p_max
select area_name, year,(max(property_percentage)) as property_max format=20.
from p.percentage
having property_percentage = max(property_percentage)
;

quit;

proc print data=p.contribution; run;
proc print data=max_population; run;
proc print data=p.p_max; run;
