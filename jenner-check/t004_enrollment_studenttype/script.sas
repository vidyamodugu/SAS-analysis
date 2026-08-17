/* Adapted from "Enrollment by student type.sas" (vidyamodugu/SAS-analysis).
 *
 * The original reads Fall_census_2017.XLS.xlsx into sasuser.univ2016 /
 * sasuser.univ2017 the same way as the residency script, then breaks
 * enrolled undergraduates down by STUDENT_TYPE_DESC (New First Time,
 * Continuing, Special non-degree, Re-Admitted, Transfer, Returning from
 * leave) with a six-way UNION query, and computes the 2016->2017
 * percentage change. This bundle substitutes a small mock roster with
 * the same columns for the Excel import, and keeps the student-type
 * breakdown and percentage-change calculation exactly as written.
 */

libname sasuser "%sysfunc(pathname(work))";

data sasuser.univ2016;
  length ENROLLED_IND $1 REGISTERED_IND $1 LEVEL $2 STUDENT_TYPE_DESC $32;
  infile datalines dlm='|';
  input ENROLLED_IND $ REGISTERED_IND $ LEVEL $ STUDENT_TYPE_DESC $ TOT_REG_HOURS FTE;
  datalines;
Y|Y|UG|New First Time|15|1
Y|Y|UG|New First Time|12|1
Y|Y|UG|Continuing|14|1
Y|Y|UG|Continuing|9|1
Y|Y|UG|Transfer|13|1
N|Y|UG|Continuing|0|0
Y|Y|UG|Re-Admitted|6|0
Y|Y|UG|Returning from leave|10|1
;
run;

data sasuser.univ2017;
  length ENROLLED_IND $1 REGISTERED_IND $1 LEVEL $2 STUDENT_TYPE_DESC $32;
  infile datalines dlm='|';
  input ENROLLED_IND $ REGISTERED_IND $ LEVEL $ STUDENT_TYPE_DESC $ TOT_REG_HOURS FTE;
  datalines;
Y|Y|UG|New First Time|16|1
Y|Y|UG|New First Time|15|1
Y|Y|UG|New First Time|14|1
Y|Y|UG|Continuing|11|1
Y|Y|UG|Transfer|12|1
Y|Y|UG|Transfer|9|1
Y|Y|UG|Re-Admitted|7|0
Y|Y|UG|Returning from leave|8|1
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

/*Create new variable enrolled(Enrolled_IND='Y' and Enrolled_IND='Y') for 2017*/
proc sql;

   title 'Enrollment dataset with numeric variables';
   CREATE TABLE sasuser.Enrolled_UG2017 AS
   select univ2017.*,
          case
             when ENROLLED_IND="Y" and REGISTERED_IND ='Y' then 1
             else 0
          end as Enrolled
      from sasuser.univ2017;

quit;

/*Calculating Undergraduates enrolled for 2016 for enrollment type by student*/

proc sql;
create table SASUSER.UGEnrollmenttype2016 as
   select 'First_Time_Graduate:' as Enrolment,
          sum(Enrolled) as UG_Enrollment2016 Label="ENR2016"
      from sasuser.Enrolled_UG2016
      where (Enrolled = 1) and (LEVEL = 'UG') and STUDENT_TYPE_DESC ="New First Time"

   union
   select 'Continuing:',
          sum(Enrolled)
      from sasuser.Enrolled_UG2016
      where (Enrolled = 1) and (LEVEL = 'UG') and STUDENT_TYPE_DESC ="Continuing"

   union
   select 'Special_non_degree_seeking:',
          sum(Enrolled)
      from sasuser.Enrolled_UG2016
      where (Enrolled = 1) and (LEVEL = 'UG') and STUDENT_TYPE_DESC ="Special (non-degree seeking)"

   union
   select 'Re_Admitted:',
          sum(Enrolled)
      from sasuser.Enrolled_UG2016
      where (Enrolled = 1) and (LEVEL = 'UG') and STUDENT_TYPE_DESC ="Re-Admitted"

   union
   select 'Transfer:',
          sum(Enrolled)
      from sasuser.Enrolled_UG2016
      where (Enrolled = 1) and (LEVEL = 'UG') and STUDENT_TYPE_DESC ="Transfer"


   union
   select 'Returningfromleave:',
          sum(Enrolled)
      from sasuser.Enrolled_UG2016
      where (Enrolled = 1) and (LEVEL = 'UG') and STUDENT_TYPE_DESC ="Returning from leave";

quit;

/*Calculating Undergraduates enrolled for 2017 for enrollment type by student*/
proc sql;
Create table SASUSER.UGEnrollmenttype2017 as
   select 'First_Time_Graduate:' as Enrolment,
          sum(Enrolled) as UG_Enrollment2017 Label="ENR2017"
      from sasuser.Enrolled_UG2017
      where (Enrolled = 1) and (LEVEL = 'UG') and STUDENT_TYPE_DESC ="New First Time"

   union
   select 'Continuing:',
          sum(Enrolled)
      from sasuser.Enrolled_UG2017
      where (Enrolled = 1) and (LEVEL = 'UG') and STUDENT_TYPE_DESC ="Continuing"

   union
   select 'Special_non_degree_seeking:',
          sum(Enrolled)
      from sasuser.Enrolled_UG2017
      where (Enrolled = 1) and (LEVEL = 'UG') and STUDENT_TYPE_DESC ="Special (non-degree seeking)"

   union
   select 'Re_Admitted:',
          sum(Enrolled)
      from sasuser.Enrolled_UG2017
      where (Enrolled = 1) and (LEVEL = 'UG') and STUDENT_TYPE_DESC ="Re-Admitted"

   union
   select 'Transfer:',
          sum(Enrolled)
      from sasuser.Enrolled_UG2017
      where (Enrolled = 1) and (LEVEL = 'UG') and STUDENT_TYPE_DESC ="Transfer"


   union
   select 'Returningfromleave:',
          sum(Enrolled)
      from sasuser.Enrolled_UG2017
      where (Enrolled = 1) and (LEVEL = 'UG') and STUDENT_TYPE_DESC ="Returning from leave";

quit;

proc sql;
  Create  table sasuser.enrollment1617 as
    select a.Enrolment, UG_Enrollment2016,UG_Enrollment2017
       from SASUSER.UGEnrollmenttype2016 as a, SASUSER.UGEnrollmenttype2017 as b
       where a.Enrolment = b.Enrolment
       order by Enrolment;
quit;

proc sql;
     create table sasuser.Percentage_Change_of_enrollment  as
    select *, ((UG_Enrollment2017 - UG_Enrollment2016)/100) as UGEnrollment_change
	from sasuser.enrollment1617;
quit;

proc print data=sasuser.Percentage_Change_of_enrollment; run;
