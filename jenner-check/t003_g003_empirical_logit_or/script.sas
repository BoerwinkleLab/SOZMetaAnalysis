%let progname = g003.sas;
ods pdf file = "g003.pdf"  style=styles.journal;

* input: ma_data2.csv
* does: - Fixed effects analysis
          Empirical logistic transform
*********************************************;
libname X "";
title "&progname: The odds ratio, empirical logistic transform (fixed effects)";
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

  n = y00+y01+y10+y11;
  if not missing(n); 
  k = 0.5;
  oddsratio = ((y00+k)*(y11+k))/((y01+k)*(y10+k));
  se = sqrt(1/(y00+k) + 1/(y11+k) + 1/(y01+k) + 1/(y10+k));
  or95cil = oddsratio / exp(1.96 * se);
  or95ciu = oddsratio * exp(1.96 * se);
  y1d = y10 + y11;
  yd1 = y01 + y11;
  p1 = y1d / n;  * rsfMRI;
  p2 = yd1 / n;  * comparative;
/*  keep id n p1 p2 oddsratio or95cil or95ciu se;*/
  label id = "Study ID"; 
  label n  = "Sample size";
  label oddsratio =  "Odds ratio"; 
  label se      = "SE of the log odds ratio";
  label or95cil = "Odds ratio, 95% CI, lower limit";
  label or95ciu = "Odds ratio, 95% CI, upper limit";
  label p1 = "Prevalence of + for rsfMRI"; 
  label p2 = "Prevalence of + for comparative";
  run;

proc contents data = A order=varnum noprint out=C(rename= name=variable); run;
title2 "Variables";
proc print data=C; var label; id variable; run;

title2 "Sorted by id";
proc sort     data=A; by id; run;
proc print    data=A; 
  var id n p1 p2 oddsratio or95cil or95ciu;
  run;

title2 "Sorted by n ";
proc sort     data=A; by n id; run;
proc print    data=A; 
  var id n p1 p2 oddsratio or95cil or95ciu;
  run;

title2 "Sorted by odds ratio";
proc sort     data=A; by oddsratio id; run;
proc print    data=A; 
  var id n p1 p2 oddsratio or95cil or95ciu;
  run;

title2 "Sorted by se";
proc sort     data=A; by se id; run;
proc print    data=A; 
  var id n p1 p2 oddsratio or95cil or95ciu se;
  run;
