/* Adapted from "Enrollment by Residency .sas" (vidyamodugu/SAS-analysis).
 *
 * The original reads Fall_census_2017.XLS.xlsx into sasuser.univ2016 /
 * sasuser.univ2017 via a libname pointed at the author's SAS Studio
 * /folders/myfolders/university directory, then derives a state code from
 * ADMIT_RESIDENCE with a length/substr rule, classifies in-state vs.
 * out-state, and sums enrolled undergraduates by region. This bundle
 * substitutes a small mock roster with the same columns
 * (ENROLLED_IND, REGISTERED_IND, ADMIT_RESIDENCE, LEVEL, TOT_REG_HOURS,
 * FTE) for the Excel import, and keeps the state/region derivation and
 * the in-state/out-state aggregation exactly as written.
 */

libname sasuser "%sysfunc(pathname(work))";

data sasuser.univ2016;
  length ENROLLED_IND $1 REGISTERED_IND $1 ADMIT_RESIDENCE $8 LEVEL $2;
  input ENROLLED_IND $ REGISTERED_IND $ ADMIT_RESIDENCE $ LEVEL $ TOT_REG_HOURS FTE;
  datalines;
Y Y TX001  UG 15 1
Y Y TX002  UG 12 1
Y Y CA003  UG 14 1
Y Y TX004  UG 9  0
N Y TX005  UG 0  0
Y Y OK006  UG 13 1
Y Y TX007  GR 9  1
Y Y NY008  GR 6  0
;
run;

/*Create new variable enrolled(Enrolled_IND='Y' and Enrolled_IND='Y') for 2016*/
proc sql;
   title 'Enrollment dataset with numeric variables';
   CREATE TABLE sasuser.Enrolled_UG2016 AS
   select univ2016.*,
          case
             when ENROLLED_IND="Y" and REGISTERED_IND ='Y' then 1
             else 0
          end as Enrolled
      from sasuser.univ2016;

quit;

/*creating state variable for 2016 enrollment data*/

proc sql;
Create Table  sasuser.region_UG2016 AS
select Enrolled_UG2016.*,
   case
       when length(admit_residence)>3 then Trim(substr(admit_residence,1,length(admit_residence)-3))
       else substr(admit_residence,1,3)
       end as state
       from sasuser.Enrolled_UG2016;
       quit;

Proc sql;
create table sasuser.instate_outstate As
select region_UG2016.*,
   case
       when state="TX" then "in state"
       else "out state/international"
       end as instate_outstate
       from sasuser.region_UG2016;
       quit;

 proc sql;
   CREATE TABLE sasuser.dummy_UG2016 AS
   select instate_outstate.*,
          case
             when instate_outstate ='in state' then 1
             else 0
          end as dummy_region
      from sasuser.instate_outstate ;
quit;

/*enrolled undergraduates in state and out state for 2016*/

proc sql;
create table SASUSER.UG_region_2016 as
   select 'in state:' as region,
          sum(Enrolled) as UG_region2016 Label="REG2016"
      from sasuser.dummy_UG2016
      where (Enrolled = 1) and (LEVEL = 'UG') and dummy_region=1

   union
   select 'out-state:',
          sum(Enrolled)
      from sasuser.dummy_UG2016
      where (Enrolled = 1) and (LEVEL = 'UG') and dummy_region=0;

quit;

proc print data=sasuser.dummy_UG2016; run;
proc print data=SASUSER.UG_region_2016; run;
