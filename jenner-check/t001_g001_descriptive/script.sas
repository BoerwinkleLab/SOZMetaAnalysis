%let progname = g001.sas;
ods pdf file = "g001.pdf"  style=styles.journal;

* input: ma_data2.csv
* does: - Descriptive
*********************************************;
libname X "";
title "&progname:";
%let csv = ma_data.csv;
*********************************************;

title2 "&csv";
data A;
  infile datalines dsd truncover;
  length id $ 32;
  input id $ modality modality_type a b c d;
  datalines;
Gnanadas 2017,3,2,4,1,1,0
Anzellotti 2010,5,2,1,0,0,0
Barron 2014 ,14,24,21,2,0,0
Bettus 2010,1,2,16,10,6,12
Boerwinkle 2017 ,4,4,27,7,2,0
Boerwinkle 2019,4,4,22,3,1,38
Chen 2017,0,1,30,2,6,4
Hunyadi 2014,2,123,4,3,3,0
Hunyadi 2015a,4,4,4,7,7,0
Hunyadi 2015b,1,2,9,3,0,0
Jann 2008,1,2,8,0,0,0
Kang 2003,2,123,7,1,0,0
Khoo 2019,3,2,16,8,7,18
Lee 2014,3,2,21,2,5,1
Morgan 2003,4,4,6,0,0,0
Reyes 2016,1,2,28,3,3,0
Wang 2007,0,1,2,0,0,0
Song 2006,0,1,2,0,0,0
Stufflebeam 2011,3,2,5,0,1,0
Su 2015,1,2,21,0,0,0
Tavares 2017,1,2,3,0,0,0
vanHoudt 2015,4,4,7,0,0,0
Weaver 2013,3,2,3,0,1,0
Yang 2015,0,1,9,2,0,0
Zhao 2019,1,2,6,0,0,0
;
run;

data A;
  set A (rename=(a=y11 b=y10 c=y01 d=y00)); * rows=rsfMRI, cols=comparative;

  n = y00 + y01 + y10 + y11;
  y0d = y00 + y01;
  yd0 = y00 + y10;
  y1d = y10 + y11;
  yd1 = y01 + y11;

  if ( 5 = modality) then modality = 1; else
  if (14 = modality) then modality = 4; 
  label modality = "Modality (0/1/2/3/4)";

  zero_margins = (0 = y0d) + (0 = y1d) + (0 = yd0) + (0 = yd1);
  label zero_margins = "Count of zero margins";

  label y11 = "a";
  label y10 = "b";
  label y01 = "c";
  label y00 = "d";

  run;

proc contents data = A order=varnum noprint out=C(rename= name=variable); run;
title2 "Variables";
proc print data=C;  var label type length format; id variable; run;

proc sort data=A; by id n; run;
title2 "Sorted by id";
proc print    data=A; 
  var  id y00 y01 y10 y11 n zero_margins modality;
  sum     y00 y01 y10 y11 n;
  run;

proc sort data=A; by n id; run;
title2 "Sorted by n";
proc print    data=A; 
  var  id y00 y01 y10 y11 n zero_margins;
  sum     y00 y01 y10 y11 n;
  run;

title2 "Modality";
proc freq data=A;
  tables modality * modality_type / missing nocol norow nopercent;
  run;
