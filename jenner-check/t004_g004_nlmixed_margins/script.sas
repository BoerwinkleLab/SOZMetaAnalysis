%let progname = g004.sas;
ods pdf file = "g004.pdf" style=styles.journal;

* input: ma_data2.csv

* does: - Separate mixed models for the two margins
*********************************************;
libname X "";
title "&progname: Separate mixed models for rsfMRI and comparative";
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
  y1d = y10 + y11;
  yd1 = y01 + y11;
  p1raw = y1d/n;
  p2raw = yd1/n;
  run;

******************************************************************;
%macro m(y, pred, ttl, out);
title2  &ttl;
proc nlmixed data=A qpoints=25 cov corr ecov ecorr;

  parms 
    beta       2.1
    log_sigma  0.33
  ; 

  eta = u + beta;
  sigma   = exp(log_sigma);
  p = 1/(1+exp(-eta));
  model &y  ~ binomial(n, p);
  random u ~ normal(0, sigma*sigma) subject = id;

  *ods output ParameterEstimates=PARMS  CovMatParmEst=COV ;
  predict eta out=&out (rename= pred=&pred);

  run;
%mend;
******************************************************************;

%m(y1d, eta1, "1. rsfMRI", PRED1);

data PRED1;
  set PRED1;
  p1 = 1/(1+exp(-eta1));
  p1l = 1/(1+exp(-lower));
  p1u = 1/(1+exp(-upper));
  run;

proc sort data=PRED1; by n id; run;
proc print data=PRED1;
  var id n p1raw p1 p1l p1u;
  run;


%m(yd1, eta2, "2. Comparative", PRED2);

data PRED2;
  set PRED2;
  p2 = 1/(1+exp(-eta2));
  p2l = 1/(1+exp(-lower));
  p2u = 1/(1+exp(-upper));
  run;

proc sort data=PRED2; by n id; run;
proc print data=PRED2;
  var id n p2raw p2 p2l p2u;
  run;

data PRED;
  merge PRED1 PRED2;
  run;

title2 "Both";
proc print data=PRED;
  var id n p1raw p1 p1l p1u p2raw p2 p2l p2u;
  run;
