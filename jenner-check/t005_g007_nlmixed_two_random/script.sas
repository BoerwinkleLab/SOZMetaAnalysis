%let progname = g007.sas;
ods pdf file = "g007.pdf"  style=styles.journal;

* input: ma_data2.csv
* xref:

* does: - Mixed models
        Two random effects per study
          
*********************************************;
libname X "";
title "&progname: Two random effects per study ";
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
  set A 
    (rename=(a=y11 b=y10 c=y01 d=y00)); * rows=rsfMRI, cols=comparative;

  n = y00 + y01 + y10 + y11;
  if not missing(n); 
  y1d = y10 + y11;
  yd1 = y01 + y11;
  keep id y00 y01 y10 y11 n;
  label y11 = "a";
  label y10 = "b";
  label y01 = "c";
  label y00 = "d";
  run;

proc sort data=A; by n id; run;
******************************************************************;

title2 "Two random effects per study";
proc nlmixed data=A qpoints=25 cov corr ecov ecorr;
  parms 
    beta1         2.3310
    beta2         1.8631
    beta3       0.006937
    log_g11       0.8691
    log_g22       0.3527
  ; 

  eta1 = u1 + beta1;
  eta2 = u2 + beta2;
  eta3 =      beta3;
  nu1 = 1/(1+exp(-eta1));  * margin 1;
  nu2 = 1/(1+exp(-eta2));  * margin 2;
  psi = exp(eta3);         * odds ratio;
  g11 = exp(log_g11);      * variance 1;
  g22 = exp(log_g22);      * variance 2;

  * Compute p11 (cell 'd' in the 2x2 table);
  a_ = 1 - psi;
  if (abs(a_) < 1e-6) then p11 = nu1*nu2;
  else do;
    b_  = 1 - a_ * (nu1 + nu2);
    c_  = -psi * nu1 * nu2;
    p_  = -0.5 * (b_ + sign(b_) * sqrt(b_**2 - 4*a_*c_));
    r1_ = p_ / a_;
    r2_ = c_ / p_;
    if (r2_ > 0) then p11=r2_; else p11=r1_;    * Mardia's root;
  end;
  p10 = nu1 - p11;
  p01 = nu2 - p11;
  p00 = 1 - (nu1 + p01);
  ll = y00*log(p00)+y01*log(p01)+y10*log(p10)+y11*log(p11);

  model y00 ~ general(ll);
  random u1 u2 ~ normal([0,0],[g11, 0, g22]) subject = id;

  estimate "g11:"  g11;
  estimate "g22:"  g22;
  ods output ParameterEstimates=PARMS  CovMatParmEst=COV ;
  predict  eta1  out=PRED1(rename= (pred=eta1 lower=eta1l upper=eta1u));
  predict  eta2  out=PRED2(rename= (pred=eta2 lower=eta2l upper=eta2u));

  run;

proc print data=PRED1; run;
proc print data=PRED2; run;

data PRED;
  merge PRED1 PRED2 ;
  p1 = 1/(1+exp(-eta1));
  p1l= 1/(1+exp(-eta1l));
  p1u= 1/(1+exp(-eta1u));
  p2 = 1/(1+exp(-eta2));
  p2l= 1/(1+exp(-eta2l));
  p2u= 1/(1+exp(-eta2u));
  run;

title2 "Prediction"; 
proc print data=PRED; 
  var id n p1 p2 p1l p1u p2l p2u;
  run;

