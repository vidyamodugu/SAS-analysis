/* Adapted from full_code_final.sas (vidyamodugu/SAS-analysis).
 *
 * The original is a 6-line PROC SQL filter/sort against p.percentage_taxheads,
 * a table the author built in an earlier interactive session and that isn't
 * shipped in the repo. This bundle substitutes a small mock table with the
 * same Area_name / Income_percentage shape so the same select/where/order-by
 * logic runs unmodified.
 */

libname p "%sysfunc(pathname(work))";

data p.percentage_taxheads;
  length Area_name $12;
  input Area_name $ Income_percentage;
  datalines;
Harris     72.4
Dallas     58.1
Travis     65.9
Bexar      54.3
Tarrant    61.7
El_Paso    47.2
Collin     69.0
Denton     55.6
;
run;

proc sql;
 select Area_name, Income_percentage
  from p.percentage_taxheads
 Where Income_percentage>60
 order by Income_percentage;
 quit;
