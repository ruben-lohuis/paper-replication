*-------------------------------------------------------------------------------
* Replication file for "The Squeaky Wheel Gets More Grease? Citizen Participation, Social Media, and Environmental Governance in China"
* Authors: Mark Buntaine, Michael Greenstone, Guojun He, Mengdi Liu, Shaoda Wang, Bing Zhang
* Date: 07/07/2023
*-------------------------------------------------------------------------------

clear all

*==============================================================================*
*                                                                              *
*                                    Tables                                    *
*                                                                              *
*==============================================================================*

*The most recent package versions are used as of September 2023.
*The estimates and output format may change slightly using different package versions.

*-------------------------------------------------------------------------------
*Table 1. Summary of Basic Facts about the Experiment
*-------------------------------------------------------------------------------

*-------------------------------------------------------------------------------
*Table 2. Balance Test 
*-------------------------------------------------------------------------------
use data/violation_before,clear

est clear
preserve 
keep if control==1 | info_to_gov==1
reg violation_so2 info_to_gov, cluster (c)
reghdfe violation_so2 info_to_gov, absorb(i.provid1) vce(cluster c)

sum violation_so2  if control==1
estadd scalar ymean = r(mean)
sum violation_so2  if control==1
estadd scalar ysd = r(sd)
est store m1
restore 

preserve 
keep if control==1 | web12369==1
reg violation_so2 web12369, cluster (c)
reghdfe violation_so2 web12369, absorb(i.provid1) vce(cluster c)
est store m2
restore 

preserve 
keep if control==1 | phone12369==1
reg violation_so2 phone12369, cluster (c)
reghdfe violation_so2 phone12369, absorb(i.provid1) vce(cluster c)
est store m3
restore 

preserve 
keep if control==1 | info_to_firm==1
reg violation_so2 info_to_firm, cluster (c)
reghdfe violation_so2 info_to_firm, absorb(i.provid1) vce(cluster c)
est store m4
restore 

preserve 
keep if control==1 | weibo==1
reg violation_so2 weibo, cluster (c)
reghdfe violation_so2 weibo, absorb(i.provid1) vce(cluster c)
est store m5
restore 


preserve 
keep if control==1 | info_to_gov==1
reg violation_cod info_to_gov, cluster (c)
reghdfe violation_cod info_to_gov, absorb(i.provid1) vce(cluster c)
sum violation_cod if control==1
estadd scalar ymean = r(mean)
sum violation_cod  if control==1
estadd scalar ysd = r(sd)
est store m6
restore 

preserve 
keep if control==1 | web12369==1
reg violation_cod  web12369, cluster (c)
reghdfe violation_cod  web12369, absorb(i.provid1) vce(cluster c)
est store m7
restore 

preserve 
keep if control==1 | phone12369==1
reg violation_cod  phone12369, cluster (c)
reghdfe violation_cod  phone12369, absorb(i.provid1) vce(cluster c)
est store m8
restore 

preserve 
keep if control==1 | info_to_firm==1
reg violation_cod  info_to_firm, cluster (c)
reghdfe violation_cod  info_to_firm, absorb(i.provid1) vce(cluster c)
est store m9
restore 

preserve 
keep if control==1 | weibo==1
reg violation_cod  weibo, cluster (c)
reghdfe violation_cod  weibo, absorb(i.provid1) vce(cluster c)
est store m10
restore 


preserve 
keep if control==1 | info_to_gov==1
reg violation info_to_gov, cluster (c)
reghdfe violation info_to_gov, absorb(i.provid1) vce(cluster c)
sum violation if control==1
estadd scalar ymean = r(mean)
sum violation  if control==1
estadd scalar ysd = r(sd)
est store m11
restore 

preserve 
keep if control==1 | web12369==1
reg violation web12369, cluster (c)
reghdfe violation web12369, absorb(i.provid1) vce(cluster c)
est store m12
restore 

preserve 
keep if control==1 | phone12369==1
reg violation phone12369, cluster (c)
reghdfe violation phone12369, absorb(i.provid1) vce(cluster c)
est store m13
restore 

preserve 
keep if control==1 | info_to_firm==1
reg violation info_to_firm, cluster (c)
reghdfe violation info_to_firm, absorb(i.provid1) vce(cluster c)
est store m14
restore 

preserve 
keep if control==1 | weibo==1
reg violation weibo, cluster (c)
reghdfe violation weibo, absorb(i.provid1) vce(cluster c)
est store m15
restore 

use data/concentration_so2_before,clear
preserve 
keep if control==1 | info_to_gov==1
reg meanstr info_to_gov, cluster (c)
reghdfe meanstr info_to_gov, absorb(i.provid1) vce(cluster c)
sum  meanstr if control==1
estadd scalar ymean = r(mean)
sum  meanstr  if control==1
estadd scalar ysd = r(sd)
est store m16
restore 

preserve 
keep if control==1 | web12369==1
reg meanstr web12369, cluster (c)
reghdfe meanstr web12369, absorb(i.provid1) vce(cluster c)
est store m17
restore 

preserve 
keep if control==1 | phone12369==1
reg meanstr phone12369, cluster (c)
reghdfe meanstr phone12369, absorb(i.provid1) vce(cluster c)
est store m18
restore 

preserve 
keep if control==1 | info_to_firm==1
reg meanstr info_to_firm, cluster (c)
reghdfe meanstr info_to_firm, absorb(i.provid1) vce(cluster c)
est store m19
restore 

preserve 
keep if control==1 | weibo==1
reg meanstr weibo, cluster (c)
reghdfe meanstr weibo, absorb(i.provid1) vce(cluster c)
est store m20
restore 

use data/concentration_cod_before,clear
preserve 
keep if control==1 | info_to_gov==1
reg meanstr info_to_gov, cluster (c)
reghdfe meanstr info_to_gov, absorb(i.provid1) vce(cluster c)
sum  meanstr if control==1
estadd scalar ymean = r(mean)
sum  meanstr  if control==1
estadd scalar ysd = r(sd)
est store m21
restore 

preserve 
keep if control==1 | web12369==1
reg meanstr web12369, cluster (c)
reghdfe meanstr web12369, absorb(i.provid1) vce(cluster c)
est store m22
restore 

preserve 
keep if control==1 | phone12369==1
reg meanstr phone12369, cluster (c)
reghdfe meanstr phone12369, absorb(i.provid1) vce(cluster c)
est store m23
restore 

preserve 
keep if control==1 | info_to_firm==1
reg meanstr info_to_firm, cluster (c)
reghdfe meanstr info_to_firm, absorb(i.provid1) vce(cluster c)
est store m24
restore 

preserve 
keep if control==1 | weibo==1
reg meanstr weibo, cluster (c)
reghdfe meanstr weibo, absorb(i.provid1) vce(cluster c)
est store m25
restore 


use data/penalty_before_gas,clear
preserve 
keep if control==1 | info_to_gov==1
reg penalty info_to_gov, cluster (c)
reghdfe penalty info_to_gov, absorb(i.provid1) vce(cluster c)
sum  penalty if control==1
estadd scalar ymean = r(mean)
sum  penalty  if control==1
estadd scalar ysd = r(sd)
est store m26
restore 

preserve 
keep if control==1 | web12369==1
reg penalty web12369, cluster (c)
reghdfe penalty web12369, absorb(i.provid1) vce(cluster c)
est store m27
restore 

preserve 
keep if control==1 | phone12369==1
reg penalty phone12369, cluster (c)
reghdfe penalty phone12369, absorb(i.provid1) vce(cluster c)
est store m28
restore 

preserve 
keep if control==1 | info_to_firm==1
reg penalty info_to_firm, cluster (c)
reghdfe penalty info_to_firm, absorb(i.provid1) vce(cluster c)
est store m29
restore 

preserve 
keep if control==1 | weibo==1
reg penalty weibo, cluster (c)
reghdfe penalty weibo, absorb(i.provid1) vce(cluster c)
est store m30
restore 


use data/penalty_before_water,clear

preserve 
keep if control==1 | info_to_gov==1
reg penalty info_to_gov, cluster (c)
reghdfe penalty info_to_gov, absorb(i.provid1) vce(cluster c)
sum  penalty if control==1
estadd scalar ymean = r(mean)
sum  penalty  if control==1
estadd scalar ysd = r(sd)
est store m31
restore 

preserve 
keep if control==1 | web12369==1
reg penalty web12369, cluster (c)
reghdfe penalty web12369, absorb(i.provid1) vce(cluster c)
est store m32
restore 

preserve 
keep if control==1 | phone12369==1
reg penalty phone12369, cluster (c)
reghdfe penalty phone12369, absorb(i.provid1) vce(cluster c)
est store m33
restore 

preserve 
keep if control==1 | info_to_firm==1
reg penalty info_to_firm, cluster (c)
reghdfe penalty info_to_firm, absorb(i.provid1) vce(cluster c)
est store m34
restore 

preserve 
keep if control==1 | weibo==1
reg penalty weibo, cluster (c)
reghdfe penalty weibo, absorb(i.provid1) vce(cluster c)
est store m35
restore 

use data/penalty_before_all,clear
preserve 
keep if control==1 | info_to_gov==1
reg penalty info_to_gov, cluster (c)
reghdfe penalty info_to_gov, absorb(i.provid1) vce(cluster c)
sum  penalty if control==1
estadd scalar ymean = r(mean)
sum  penalty  if control==1
estadd scalar ysd = r(sd)
est store m36
restore

preserve 
keep if control==1 | web12369==1
reg penalty web12369, cluster (c)
reghdfe penalty web12369, absorb(i.provid1) vce(cluster c)
est store m37
restore 

preserve 
keep if control==1 | phone12369==1
reg penalty phone12369, cluster (c)
reghdfe penalty phone12369, absorb(i.provid1) vce(cluster c)
est store m38
restore 

preserve 
keep if control==1 | info_to_firm==1
reg penalty info_to_firm, cluster (c)
reghdfe penalty info_to_firm, absorb(i.provid1) vce(cluster c)
est store m39
restore 

preserve 
keep if control==1 | weibo==1
reg penalty weibo, cluster (c)
reghdfe penalty weibo, absorb(i.provid1) vce(cluster c)
est store m40
restore 


use data/freq_vio.dta,clear
preserve 
keep if control==1 | info_to_gov==1
reghdfe freq_vio info_to_gov, absorb(i.provid1) vce(cluster c)

sum freq_vio  if control==1
estadd scalar ymean = r(mean)
sum freq_vio  if control==1
estadd scalar ysd = r(sd)
est store m41
restore 
preserve 
keep if control==1 | web12369==1
reghdfe  freq_vio web12369, absorb(i.provid1) vce(cluster c)
est store m42
restore 

preserve 
keep if control==1 | phone12369==1
reghdfe  freq_vio phone12369, absorb(i.provid1) vce(cluster c)
est store m43
restore 

preserve 
keep if control==1 | info_to_firm==1
reghdfe  freq_vio info_to_firm, absorb(i.provid1) vce(cluster c)
est store m44
restore 

preserve 
keep if control==1 | weibo==1
reghdfe  freq_vio weibo, absorb(i.provid1) vce(cluster c)
est store m45
restore 

use data/indus,clear
replace indus_2=1 if indus_3==1
label variable indus_1 "Mining Industry"
label variable indus_2 "Manufacturing & Powerplants"
label variable indus_3 "Power Plants"
label variable indus_4 "Sewage Treatment Plants"
label variable indus_5 "Others"




forvalues i=1/5{
preserve 
keep if control==1 | info_to_gov==1
reg indus_`i' info_to_gov, cluster (c)
reghdfe indus_`i' info_to_gov, absorb(i.provid1) vce(cluster c)
sum  indus_`i' if control==1
estadd scalar ymean = r(mean)
sum  indus_`i'  if control==1
estadd scalar ysd = r(sd)
est store mi1`i'
restore

preserve 
keep if control==1 | web12369==1
reg indus_`i' web12369, cluster (c)
reghdfe indus_`i' web12369, absorb(i.provid1) vce(cluster c)
est store mi2`i'
restore 

preserve 
keep if control==1 | phone12369==1
reg indus_`i' phone12369, cluster (c)
reghdfe indus_`i' phone12369, absorb(i.provid1) vce(cluster c)
est store mi3`i'
restore 

preserve 
keep if control==1 | info_to_firm==1
reg indus_`i' info_to_firm, cluster (c)
reghdfe indus_`i' info_to_firm, absorb(i.provid1) vce(cluster c)
est store mi4`i'
restore 

preserve 
keep if control==1 | weibo==1
reg indus_`i' weibo, cluster (c)
reghdfe indus_`i' weibo, absorb(i.provid1) vce(cluster c)
est store mi5`i'
restore 
}

esttab m* using result/Table2.csv,replace varwidth(40) modelwidth(8) nogap noconstant se label nostar nonotes noobs s(ymean ysd ,label("Control Mean" "Control SD" )) b(3) se(3)

preserve
import delimited result/Table2.csv, delimiter(",=", collapse) clear 
drop v1
export excel using result/Table2.xlsx, sheet("T2", replace)
erase result/Table2.csv
restore

*-------------------------------------------------------------------------------
*Table 3. Pollution Appeals and Firm Violations / Emission Concentrations
*-------------------------------------------------------------------------------
use data/violation_rr,clear
est clear
reghdfe count private_post public_post,absorb(id day)  vce(cluster  city_id1 week_pos)
test private_post=public_post
local sign_12=sign(_b[private_post]-_b[public_post])
display "H_0: T1 coef >= T2 coef. p-value = " 1-normal(`sign_12'*sqrt(r(F)))
estadd scalar ftest5=1-normal(`sign_12'*sqrt(r(F)))

sum count  if firm_group == 7
estadd scalar ymean = r(mean)
sum  count  if firm_group == 7
estadd scalar ysd = r(sd)
estadd local Firm_FE "Yes"
estadd local Day_FE "Yes"
est store m1

reghdfe count private_post public_post,absorb(id i.day##i.prov_id1) vce(cluster  city_id1 week_pos)
test private_post=public_post
local sign_12=sign(_b[private_post]-_b[public_post])
display "H_0: T1 coef >= T2 coef. p-value = " 1-normal(`sign_12'*sqrt(r(F)))
estadd scalar ftest5=1-normal(`sign_12'*sqrt(r(F)))

sum count  if firm_group == 7
estadd scalar ymean = r(mean)
sum  count  if firm_group == 7
estadd scalar ysd = r(sd)
estadd local Firm_FE "Yes"
estadd local Prov_day_FE "Yes"
est store m2

use data/so2_rr,clear
bysort day prov_id1 pollutantcode:egen total_by_prov=mean(meanstre)
replace meanstre=. if meanstre== total_by_prov

reghdfe meanstre private_post public_post ,absorb(id day) vce(cluster  city_id1 week_pos)
test private_post=public_post
local sign_12=sign(_b[private_post]-_b[public_post])
display "H_0: T1 coef >= T2 coef. p-value = " 1-normal(`sign_12'*sqrt(r(F)))
estadd scalar ftest5=1-normal(`sign_12'*sqrt(r(F)))
sum meanstre  if firm_group == 7
estadd scalar ymean = r(mean)
sum  meanstre  if firm_group == 7
estadd scalar ysd = r(sd)
estadd local Firm_FE "Yes"
estadd local Day_FE "Yes"
est store m3

reghdfe meanstre private_post public_post  ,absorb(id i.day##i.prov_id1) vce(cluster  city_id1 week_pos)
test private_post=public_post
local sign_12=sign(_b[private_post]-_b[public_post])
display "H_0: T1 coef >= T2 coef. p-value = " 1-normal(`sign_12'*sqrt(r(F)))
estadd scalar ftest5=1-normal(`sign_12'*sqrt(r(F)))
sum meanstre  if firm_group == 7
estadd scalar ymean = r(mean)
local c=100/r(mean)
sum  meanstre if firm_group == 7
estadd scalar ysd = r(sd)
estadd local Firm_FE "Yes"
estadd local Prov_day_FE "Yes"
est store m4
 
use data/cod_rr,clear
bysort day prov_id1 pollutantcode:egen total_by_prov=mean(meanstre)
replace meanstre=. if meanstre== total_by_prov

reghdfe meanstre private_post public_post ,absorb(id day) vce(cluster  city_id1 week_pos)
test private_post=public_post
local sign_12=sign(_b[private_post]-_b[public_post])
display "H_0: T1 coef >= T2 coef. p-value = " 1-normal(`sign_12'*sqrt(r(F)))
estadd scalar ftest5=1-normal(`sign_12'*sqrt(r(F)))
sum meanstre  if firm_group == 7
estadd scalar ymean = r(mean)
sum  meanstre  if firm_group == 7
estadd scalar ysd = r(sd)
estadd local Firm_FE "Yes"
estadd local Day_FE "Yes"
est store m5

reghdfe meanstre private_post public_post  ,absorb(id i.day##i.prov_id1) vce(cluster  city_id1 week_pos)
test private_post=public_post
local sign_12=sign(_b[private_post]-_b[public_post])
display "H_0: T1 coef >= T2 coef. p-value = " 1-normal(`sign_12'*sqrt(r(F)))
estadd scalar ftest5=1-normal(`sign_12'*sqrt(r(F)))
sum meanstre  if firm_group == 7
estadd scalar ymean = r(mean)
local c=100/r(mean)
sum  meanstre if firm_group == 7
estadd scalar ysd = r(sd)
estadd local Firm_FE "Yes"
estadd local Prov_day_FE "Yes"
est store m6


esttab m1 m2 m3 m4 m5 m6 using result/Table3.rtf,replace varwidth(40) modelwidth(8) nogap onecell noconstant se label nostar s(ftest5  ymean ysd Firm_FE Day_FE  Prov_day_FE N,fmt(%9.2f %9.3f %9.3f %9.0f  %9.0f  %9.0f  %9.0f) label("H0: T1<T2" "Control Mean"  "Control SD"  "Firm FE" "Day FE" "Province by Day FE" "Observations"))  nonotes nonumbers  mtitles("(1a) Violation" "(1b) Violation" "(2a) SO2" "(2b) SO2"  "(3a) COD" "(3b) COD") title("Table 3. Pollution Appeals and Firm Violations / Emission Concentrations") b(3) se(3) 

*-------------------------------------------------------------------------------
*Table 4. Heterogeneity Analyses on Firm Violations / Emission Concentrations
*-------------------------------------------------------------------------------
use data/violation_rr,clear
gen private_post_soe=private_post*soe
gen public_post_soe=public_post*soe
gen private_post_consumer=private_post*consumer
gen public_post_consumer=public_post*consumer
gen private_post_high_pre=private_post*high_pre
gen public_post_high_pre=public_post*high_pre
gen post_soe=post*soe
gen post_consumer=post*consumer
gen post_high_pre=post*high_pre


label variable private_post_soe "Private Appeals (T1*Post)*SOE"
label variable public_post_soe "Public Appeals (T2*Post)*SOE"
label variable private_post_consumer "Private Appeals (T1*Post)*Final"
label variable  public_post_consumer "Public Appeals (T2*Post)*Final"
label variable  private_post_high_pre "Private Appeals (T1*Post)*Frequent"
label variable  public_post_high_pre "Public Appeals (T2*Post)*Frequent"
label variable  post_soe "Post*SOE"
label variable  post_consumer "Post*Final"
label variable  post_high_pre "Post*Frequent"


est clear
reghdfe count private_post public_post private_post_soe public_post_soe  post_soe,absorb(id i.day##i.prov_id1) vce(cluster city_id1 week_pos)
estadd local Firm_FE "Yes"
estadd local Prov_day_FE "Yes"
est store m1

reghdfe count private_post public_post private_post_consumer public_post_consumer  post_consumer,absorb(id i.day##i.prov_id1) vce(cluster city_id1 week_pos)
estadd local Firm_FE "Yes"
estadd local Prov_day_FE "Yes"
est store m2

reghdfe count private_post public_post  private_post_high_pre public_post_high_pre post_high_pre,absorb(id i.day##i.prov_id1) vce(cluster city_id1 week_pos)
estadd local Firm_FE "Yes"
estadd local Prov_day_FE "Yes"
est store m3


*Concentration analysis
use data/so2_rr,clear
gen private_post_soe=private_post*soe
gen public_post_soe=public_post*soe
gen private_post_consumer=private_post*consumer
gen public_post_consumer=public_post*consumer
gen private_post_high_pre=private_post*high_pre
gen public_post_high_pre=public_post*high_pre
gen post_soe=post*soe
gen post_consumer=post*consumer
gen post_high_pre=post*high_pre


label variable private_post_soe "Private Appeals (T1*Post)*SOE"
label variable public_post_soe "Public Appeals (T2*Post)*SOE"
label variable private_post_consumer "Private Appeals (T1*Post)*Final"
label variable  public_post_consumer "Public Appeals (T2*Post)*Final"
label variable  private_post_high_pre "Private Appeals (T1*Post)*Frequent"
label variable  public_post_high_pre "Public Appeals (T2*Post)*Frequent"
label variable  post_soe "Post*SOE"
label variable  post_consumer "Post*Final"
label variable  post_high_pre "Post*Frequent"

reghdfe meanstre  private_post public_post private_post_soe public_post_soe  post_soe,absorb(id i.day##i.prov_id1)  vce(cluster city_id1 week_pos)
estadd local Firm_FE "Yes"
estadd local Prov_day_FE "Yes"
est store m4

reghdfe meanstre  private_post public_post private_post_consumer public_post_consumer  post_consumer,absorb(id i.day##i.prov_id1)  vce(cluster city_id1 week_pos)
estadd local Firm_FE "Yes"
estadd local Prov_day_FE "Yes"
est store m5

reghdfe meanstre private_post public_post  private_post_high_pre public_post_high_pre post_high_pre,absorb(id i.day##i.prov_id1)  vce(cluster city_id1 week_pos)
estadd local Firm_FE "Yes"
estadd local Prov_day_FE "Yes"
est store m6


use data/cod_rr,clear
gen private_post_soe=private_post*soe
gen public_post_soe=public_post*soe
gen private_post_consumer=private_post*consumer
gen public_post_consumer=public_post*consumer
gen private_post_high_pre=private_post*high_pre
gen public_post_high_pre=public_post*high_pre
gen post_soe=post*soe
gen post_consumer=post*consumer
gen post_high_pre=post*high_pre


label variable private_post_soe "Private Appeals (T1*Post)*SOE"
label variable public_post_soe "Public Appeals (T2*Post)*SOE"
label variable private_post_consumer "Private Appeals (T1*Post)*Final"
label variable  public_post_consumer "Public Appeals (T2*Post)*Final"
label variable  private_post_high_pre "Private Appeals (T1*Post)*Frequent"
label variable  public_post_high_pre "Public Appeals (T2*Post)*Frequent"
label variable  post_soe "Post*SOE"
label variable  post_consumer "Post*Final"
label variable  post_high_pre "Post*Frequent"

reghdfe meanstre  private_post public_post private_post_soe public_post_soe  post_soe,absorb(id i.day##i.prov_id1)  vce(cluster city_id1 week_pos)
estadd local Firm_FE "Yes"
estadd local Prov_day_FE "Yes"
est store m7

reghdfe meanstre  private_post public_post private_post_consumer public_post_consumer  post_consumer,absorb(id i.day##i.prov_id1)  vce(cluster city_id1 week_pos)
estadd local Firm_FE "Yes"
estadd local Prov_day_FE "Yes"
est store m8

reghdfe meanstre private_post public_post  private_post_high_pre public_post_high_pre post_high_pre,absorb(id i.day##i.prov_id1)  vce(cluster city_id1 week_pos)
estadd local Firm_FE "Yes"
estadd local Prov_day_FE "Yes"
est store m9

esttab m1 m4 m7 m2 m5 m8 m3 m6 m9 using result/Table4.rtf,replace varwidth(40) modelwidth(8) nogap onecell noconstant se label nostar s(Firm_FE  Prov_day_FE N, label("Firm FE" "Province  by Day FE" "Observations" ) fmt(%9.2f %9.2f %9.0f)) nonotes nonumbers  mtitles("(1a) Violation" "(1b) SO2"  "(1c) COD" "(2a) Violation" "(2b) SO2"  "(2c) COD"  "(3a)  Violation" "(3b) SO2" "(3c) COD") title("Table 4. Heterogeneity Analyses on Firm Violations and Emission Concentrations") b(3) se(3)

 
*-------------------------------------------------------------------------------
*Table 5. Social Media Publicity and Government Responsiveness
*-------------------------------------------------------------------------------
use data/weibo_data,clear
est clear
reghdfe response random_like,absorb(month)
sum response if random_like == 0
estadd scalar ymean = r(mean)
sum response if random_like == 0 
estadd scalar ysd = r(sd)
estimates store m1
reghdfe response random_like,absorb(month provinceid)
sum response if random_like == 0 
estadd scalar ymean = r(mean)
sum response if random_like == 0 
estadd scalar ysd = r(sd)
estimates store m2
reghdfe response_l random_like,absorb(month)
sum response_l if random_like == 0 
estadd scalar ymean = r(mean)
sum response_l if random_like == 0 
estadd scalar ysd = r(sd)
estimates store m3
reghdfe response_l random_like,absorb(month provinceid)
sum response_l if random_like == 0
estadd scalar ymean = r(mean)
sum response_l if random_like == 0
estadd scalar ysd = r(sd)
estimates store m4
reghdfe  monitor  random_like,absorb(month)
sum  monitor if random_like == 0
estadd scalar ymean = r(mean)
sum  monitor if random_like == 0 
estadd scalar ysd = r(sd)
estimates store m5
reghdfe  monitor  random_like,absorb(month provinceid)
sum  monitor if random_like == 0
estadd scalar ymean = r(mean)
sum  monitor if random_like == 0
estadd scalar ysd = r(sd)
estimates store m6
estadd local Month_FE "Yes", replace : m1 m2 m3 m4 m5 m6
estadd local Prov_FE "Yes", replace : m2 m4 m6

esttab m1 m2 m3 m4 m5 m6 using  result/Table5.rtf,replace   modelwidth(6)  nogap  noconstant nonumbers se label nostar s(ymean ysd Month_FE Prov_FE  N, label("Control Mean"  "Control SD"  "Day FE" "Province FE"  "Observations" ) fmt(%9.2f %9.2f %9.3f %9.3f %9.0f)) mtitles("(1a) Whether Respond" "(1b) Whether Respond" "(2a) Response Length" "(2b) Response Length "  "(3a) Onsite Audit"  "(3b) Onsite Audit")  title("Table 5. Social Media Publicity and Government Responsiveness") nonotes se(3) b(3)


*-------------------------------------------------------------------------------
*Table 6. General Equilibrium Effects of Pollution Appeals
*-------------------------------------------------------------------------------
use data/violation_rr,clear
preserve
keep if control==1
tab high
est clear
reghdfe count high_post,absorb(id day) vce(cluster city_id1 week_pos)
sum count  
estadd scalar ymean = r(mean)
sum  count
estadd scalar ysd = r(sd)
est store m1
reghdfe count high_post,absorb(id i.day##i.prov_id1) vce(cluster city_id1 week_pos)
sum count 
estadd scalar ymean = r(mean)
sum  count 
estadd scalar ysd = r(sd)
est store m2
restore 

preserve
keep if control==0
tab high
reghdfe count high_post,absorb(id day) vce(cluster city_id1 week_pos)
sum count  
estadd scalar ymean = r(mean)
sum  count
estadd scalar ysd = r(sd)
est store m3
reghdfe count high_post,absorb(id i.day##i.prov_id1) vce(cluster city_id1 week_pos)
sum count 
estadd scalar ymean = r(mean)
sum  count 
estadd scalar ysd = r(sd)
est store m4
restore

*SO2
use data/so2_rr,clear
preserve
keep if control==1
bysort day prov_id1 pollutantcode:egen total_by_prov=mean(meanstre)
replace meanstre=. if meanstre== total_by_prov
sum meanstre ,d
reghdfe meanstre high_post,absorb(id day) vce(cluster city_id1 week_pos)
sum meanstre 
estadd scalar ymean = r(mean)
sum  meanstre
estadd scalar ysd = r(sd)
est store m5
reghdfe meanstre high_post,absorb(id i.day##i.prov_id1) vce(cluster city_id1 week_pos)
sum meanstre
estadd scalar ymean = r(mean)
sum meanstre
estadd scalar ysd = r(sd)
est store m6
restore 

*COD
use data/cod_rr,clear
preserve
keep if control==1
bysort day prov_id1 pollutantcode:egen total_by_prov=mean(meanstre)
replace meanstre=. if meanstre== total_by_prov
sum meanstre ,d
reghdfe meanstre high_post,absorb(id day) vce(cluster city_id1 week_pos)
sum meanstre 
estadd scalar ymean = r(mean)
sum  meanstre
estadd scalar ysd = r(sd)
est store m7
reghdfe meanstre high_post,absorb(id i.day##i.prov_id1) vce(cluster city_id1 week_pos)
sum meanstre
estadd scalar ymean = r(mean)
sum meanstre
estadd scalar ysd = r(sd)
est store m8
restore

*SO2
use data/so2_rr,clear

preserve
keep if control==0
bysort day prov_id1 pollutantcode:egen total_by_prov=mean(meanstre)
replace meanstre=. if meanstre== total_by_prov
sum meanstre ,d
reghdfe meanstre high_post,absorb(id day) vce(cluster city_id1 week_pos)
sum meanstre 
estadd scalar ymean = r(mean)
sum  meanstre
estadd scalar ysd = r(sd)
est store m9
reghdfe meanstre high_post,absorb(id i.day##i.prov_id1) vce(cluster city_id1 week_pos)
sum meanstre
estadd scalar ymean = r(mean)
sum meanstre
estadd scalar ysd = r(sd)
est store m10
restore 

*COD
use data/cod_rr,clear
preserve
keep if control==0
bysort day prov_id1 pollutantcode:egen total_by_prov=mean(meanstre)
replace meanstre=. if meanstre== total_by_prov
sum meanstre ,d
reghdfe meanstre high_post,absorb(id day) vce(cluster city_id1 week_pos)
sum meanstre 
estadd scalar ymean = r(mean)
sum  meanstre
estadd scalar ysd = r(sd)
est store m11
reghdfe meanstre high_post,absorb(id i.day##i.prov_id1) vce(cluster city_id1 week_pos)
sum meanstre
estadd scalar ymean = r(mean)
sum meanstre
estadd scalar ysd = r(sd)
est store m12
restore 

estadd local Firm_FE "Yes", replace : m1 m2 m3 m4 m5 m6 m7 m8 m9 m10 m11 m12
estadd local Day_FE "Yes", replace : m1 m3 m5 m7 m9 m11
estadd local Prov_day_FE "Yes", replace :m2 m4 m6 m8 m10 m12

esttab m1 m2 m5 m6 m7 m8 using result/Table6.rtf,replace  varwidth(40) modelwidth(8)  nogap noconstant se label refcat(high_post "Panel A: Control Group", nolabel)  nostar s(ymean ysd  Firm_FE Day_FE Prov_day_FE  N ,fmt(%9.3f %9.3f %9.0f %9.0f %9.0f  %9.0f) label("Control Mean"  "Control SD"  "Firm FE" "Day FE" "Province by Day FE" "Observations" )) nonumbers nonotes se(3) b(3) mtitles("(1a) Violation" "(1b) Violation" "(2a) SO2" "(2b) SO2"  "(3a) COD" "(3b) COD") title("Table 6. General Equilibrium Effects of Pollution Appeals") 
esttab m3 m4 m9 m10 m11 m12 using result/Table6.rtf,append varwidth(40) modelwidth(8) nogap noconstant se label refcat(high_post "Panel B: Treatment Group", nolabel) nostar s(N ,fmt(%9.0f) label("Observations")) nomtitles nonotes nonum  se(3) b(3)


*-------------------------------------------------------------------------------
*Table 7. Pollution Appeals and Ambient Air Pollution Levels
*-------------------------------------------------------------------------------
use data/ambient_data,clear
tostring time,gen(date)
gen day=date(date,"YMD")
gen week=week(day)

est clear
reghdfe valueSO2_24h post_high,absorb(citycode time) vce(cluster city week)
sum  valueSO2_24h  if high==0
estadd scalar ymean = r(mean)
sum  valueSO2_24h  if high==0
estadd scalar ysd = r(sd)
est store m1
reghdfe valueSO2_24h post_high ,absorb(citycode i.time##i.prov_code) vce(cluster city week)
sum  valueSO2_24h  if high==0
estadd scalar ymean = r(mean)
sum  valueSO2_24h  if high==0
estadd scalar ysd = r(sd)
est store m2
estadd local City_FE "Yes", replace : m1 m2
estadd local Day_FE "Yes", replace : m1 
estadd local Prov_day_FE "Yes", replace : m2
esttab m1 m2 using  result/Table7.rtf,replace varwidth(40) modelwidth(8)   nogap noconstant se label nostar nonumbers s(ymean ysd City_FE Day_FE Prov_day_FE N,fmt(%9.2f %9.2f %9.0f %9.0f %9.0f  %9.0f) label("Control Mean"  "Control SD"  "City FE" "Day FE" "Province by Day FE" "Observations" ))  mtitles("(1a) SO2" "(1b) SO2") title("Table 7. Pollution Appeals and Ambient Air Pollution Levels") nonote se(2) b(2)

*-------------------------------------------------------------------------------
*Table A1. Industry Distribution
*-------------------------------------------------------------------------------
use data/indus,clear
gen count=1
collapse (sum) count,by(industry_clean firm_group)
preserve 
keep if firm_group==7
egen total=sum(count)
drop if industry_clean==.
gsort -count
gen rate=count/total
keep industry_clean rate 
rename rate control_rate
tempfile control
save `control'
restore 

preserve 
keep if firm_group==6 
egen total=sum(count)
drop if industry_clean==.
gsort -count
gen rate=count/total
keep industry_clean rate 
rename rate info_to_gov_rate
tempfile info_to_gov
save `info_to_gov'
restore 

preserve 
keep if firm_group==2
egen total=sum(count)
drop if industry_clean==.
gsort -count
gen rate=count/total
keep industry_clean rate 
rename rate web12369_rate
tempfile web12369
save `web12369'
restore 

preserve 
keep if firm_group==3 | firm_group==4
collapse (sum) count,by(industry_clean)
egen total=sum(count)
drop if industry_clean==.
gsort -count
gen rate=count/total
keep industry_clean rate 
rename rate phone12369_rate
tempfile phone12369
save `phone12369'
restore 

preserve 
keep if firm_group==5 | firm_group==4
collapse (sum) count,by(industry_clean)
egen total=sum(count)
drop if industry_clean==.
gsort -count
gen rate=count/total
keep industry_clean rate 
rename rate info_to_firm_rate
tempfile info_to_firm
save `info_to_firm'
restore 

preserve 
keep if firm_group==1
egen total=sum(count)
drop if industry_clean==.
gsort -count
gen rate=count/total
keep industry_clean rate 
rename rate weibo_rate
tempfile weibo
save `weibo'
restore 

use `control',clear
merge 1:1 industry_clean using `info_to_gov'
drop _merge
merge 1:1 industry_clean using `web12369'
drop _merge
merge 1:1 industry_clean using `phone12369'
drop _merge
merge 1:1 industry_clean using `info_to_firm'
drop _merge
merge 1:1 industry_clean using `weibo'
drop _merge
gsort -weibo_rate
keep in 1/16
export excel using result/TableA1.xlsx, sheet("TA1", replace) firstrow(variables)


*-------------------------------------------------------------------------------
*Table A2. Pollution Appeals and Verified Environmental Violations
*-------------------------------------------------------------------------------
use data/verified_data,clear
est clear
reghdfe count private_post public_post,absorb(id day) vce(cluster city_id1 week_pos)
test private_post=public_post
local sign_12=sign(_b[private_post]-_b[public_post])
display "H_0: T1 coef >= T2 coef. p-value = " 1-normal(`sign_12'*sqrt(r(F)))
estadd scalar ftest5=1-normal(`sign_12'*sqrt(r(F)))

sum count  if firm_group == 7
estadd scalar ymean = r(mean)
sum  count  if firm_group == 7
estadd scalar ysd = r(sd)
estadd local Firm_FE "Yes"
estadd local Day_FE "Yes"
est store m1

reghdfe count private_post public_post,absorb(id i.day##i.prov_id1) vce(cluster  city_id1 week_pos)
test private_post=public_post
local sign_12=sign(_b[private_post]-_b[public_post])
display "H_0: T1 coef >= T2 coef. p-value = " 1-normal(`sign_12'*sqrt(r(F)))
estadd scalar ftest5=1-normal(`sign_12'*sqrt(r(F)))

sum count  if firm_group == 7
estadd scalar ymean = r(mean)
sum  count  if firm_group == 7
estadd scalar ysd = r(sd)
estadd local Firm_FE "Yes"
estadd local Prov_day_FE "Yes"
est store m2

reghdfe count info_gov_post web12369_post phone12369_post info_firm_post call_both_post weibo_post,absorb(id day) vce(cluster city_id1 week_pos)
test info_gov_post=web12369_post=phone12369_post=info_firm_post
display "H_0: T1A=T1B=T1C=T1D p-value = " r(p)
estadd scalar ftest =  r(p)
sum count  if firm_group == 7
estadd scalar ymean = r(mean)
sum  count  if firm_group == 7
estadd scalar ysd = r(sd)
estadd local Firm_FE "Yes"
estadd local Day_FE "Yes"
est store m3

reghdfe count info_gov_post  web12369_post  phone12369_post info_firm_post  call_both_post  weibo_post ,absorb(id i.day##i.prov_id1) vce(cluster  city_id1 week_pos)
test info_gov_post=web12369_post=phone12369_post=info_firm_post
display "H_0: T1A=T1B=T1C=T1D p-value = " r(p)
estadd scalar ftest =  r(p)
sum count  if firm_group == 7
estadd scalar ymean = r(mean)
sum  count  if firm_group == 7
estadd scalar ysd = r(sd)
estadd local Firm_FE "Yes"
estadd local Prov_day_FE "Yes"
est store m4

esttab m1 m2 using result/TableA2.rtf,replace varwidth(40) modelwidth(8) nogap onecell noconstant se label nostar refcat(private_post  "Panel A. Impacts of Private and Public Appeals", nolabel)  s(ftest5  ,fmt(%9.3f) label("H0: T1<T2" )) title("Table A2. Pollution Appeals and Verified Environmental Violations") nonotes noobs mtitles("(1a) Violation" "(1b) Violation")  nonumbers b(3) se(3) 
esttab m3 m4 using result/TableA2.rtf,append varwidth(40) modelwidth(8) nogaps onecell noconstant se label nostar refcat( info_gov_post "Panel B. Impacts of the Sub-Treatments" , nolabel) s(ftest ymean ysd Firm_FE Day_FE  Prov_day_FE N,fmt(%9.2f %9.3f %9.3f %9.0f  %9.0f  %9.0f  %9.0f) label("H0: T1A=T1B=T1C=T1D" "Control Mean"  "Control SD"  "Firm FE" "Day FE" "Province by Day FE" "Observations" ))  nonotes  nomtitles  nonumbers b(3) se(3) 


*-------------------------------------------------------------------------------
*Table A3. Robustness Checks using Alternative Clusters
*-------------------------------------------------------------------------------
*city by treatment cluster
use data/violation_rr,clear
est clear
reghdfe count private_post public_post,absorb(id day)  vce(cluster city_id1 firm_group)
test private_post=public_post
local sign_12=sign(_b[private_post]-_b[public_post])
display "H_0: T1 coef >= T2 coef. p-value = " 1-normal(`sign_12'*sqrt(r(F)))
estadd scalar ftest5=1-normal(`sign_12'*sqrt(r(F)))

sum count  if firm_group == 7
estadd scalar ymean = r(mean)
sum  count  if firm_group == 7
estadd scalar ysd = r(sd)
estadd local Firm_FE "Yes"
estadd local Day_FE "Yes"
est store m1

reghdfe count private_post public_post,absorb(id i.day##i.prov_id1) vce(cluster city_id1 firm_group)
test private_post=public_post
local sign_12=sign(_b[private_post]-_b[public_post])
display "H_0: T1 coef >= T2 coef. p-value = " 1-normal(`sign_12'*sqrt(r(F)))
estadd scalar ftest5=1-normal(`sign_12'*sqrt(r(F)))

sum count  if firm_group == 7
estadd scalar ymean = r(mean)
sum  count  if firm_group == 7
estadd scalar ysd = r(sd)
estadd local Firm_FE "Yes"
estadd local Prov_day_FE "Yes"
est store m2

use data/so2_rr,clear
bysort day prov_id1 pollutantcode:egen total_by_prov=mean(meanstre)
replace meanstre=. if meanstre== total_by_prov

reghdfe meanstre private_post public_post ,absorb(id day) vce(cluster city_id1 firm_group)
test private_post=public_post
local sign_12=sign(_b[private_post]-_b[public_post])
display "H_0: T1 coef >= T2 coef. p-value = " 1-normal(`sign_12'*sqrt(r(F)))
estadd scalar ftest5=1-normal(`sign_12'*sqrt(r(F)))
sum meanstre  if firm_group == 7
estadd scalar ymean = r(mean)
sum  meanstre  if firm_group == 7
estadd scalar ysd = r(sd)
estadd local Firm_FE "Yes"
estadd local Day_FE "Yes"
est store m3

reghdfe meanstre private_post public_post  ,absorb(id i.day##i.prov_id1) vce(cluster city_id1 firm_group)
test private_post=public_post
local sign_12=sign(_b[private_post]-_b[public_post])
display "H_0: T1 coef >= T2 coef. p-value = " 1-normal(`sign_12'*sqrt(r(F)))
estadd scalar ftest5=1-normal(`sign_12'*sqrt(r(F)))
sum meanstre  if firm_group == 7
estadd scalar ymean = r(mean)
local c=100/r(mean)
sum  meanstre if firm_group == 7
estadd scalar ysd = r(sd)
estadd local Firm_FE "Yes"
estadd local Prov_day_FE "Yes"
est store m4

 
use data/cod_rr,clear
bysort day prov_id1 pollutantcode:egen total_by_prov=mean(meanstre)
replace meanstre=. if meanstre== total_by_prov

reghdfe meanstre private_post public_post ,absorb(id day) vce(cluster city_id1 firm_group)
test private_post=public_post
local sign_12=sign(_b[private_post]-_b[public_post])
display "H_0: T1 coef >= T2 coef. p-value = " 1-normal(`sign_12'*sqrt(r(F)))
estadd scalar ftest5=1-normal(`sign_12'*sqrt(r(F)))
sum meanstre  if firm_group == 7
estadd scalar ymean = r(mean)
sum  meanstre  if firm_group == 7
estadd scalar ysd = r(sd)
estadd local Firm_FE "Yes"
estadd local Day_FE "Yes"
est store m5

reghdfe meanstre private_post public_post  ,absorb(id i.day##i.prov_id1) vce(cluster city_id1 firm_group)
test private_post=public_post
local sign_12=sign(_b[private_post]-_b[public_post])
display "H_0: T1 coef >= T2 coef. p-value = " 1-normal(`sign_12'*sqrt(r(F)))
estadd scalar ftest5=1-normal(`sign_12'*sqrt(r(F)))
sum meanstre  if firm_group == 7
estadd scalar ymean = r(mean)
local c=100/r(mean)
sum  meanstre if firm_group == 7
estadd scalar ysd = r(sd)
estadd local Firm_FE "Yes"
estadd local Prov_day_FE "Yes"
est store m6

*city cluster
use data/violation_rr,clear
reghdfe count private_post public_post,absorb(id day)  vce(cluster city_id1)
test private_post=public_post
local sign_12=sign(_b[private_post]-_b[public_post])
display "H_0: T1 coef >= T2 coef. p-value = " 1-normal(`sign_12'*sqrt(r(F)))
estadd scalar ftest5=1-normal(`sign_12'*sqrt(r(F)))

sum count  if firm_group == 7
estadd scalar ymean = r(mean)
sum  count  if firm_group == 7
estadd scalar ysd = r(sd)
estadd local Firm_FE "Yes"
estadd local Day_FE "Yes"
est store m7

reghdfe count private_post public_post,absorb(id i.day##i.prov_id1) vce(cluster  city_id1)
test private_post=public_post
local sign_12=sign(_b[private_post]-_b[public_post])
display "H_0: T1 coef >= T2 coef. p-value = " 1-normal(`sign_12'*sqrt(r(F)))
estadd scalar ftest5=1-normal(`sign_12'*sqrt(r(F)))

sum count  if firm_group == 7
estadd scalar ymean = r(mean)
sum  count  if firm_group == 7
estadd scalar ysd = r(sd)
estadd local Firm_FE "Yes"
estadd local Prov_day_FE "Yes"
est store m8

use data/so2_rr,clear
bysort day prov_id1 pollutantcode:egen total_by_prov=mean(meanstre)
replace meanstre=. if meanstre== total_by_prov

reghdfe meanstre private_post public_post ,absorb(id day) vce(cluster  city_id1)
test private_post=public_post
local sign_12=sign(_b[private_post]-_b[public_post])
display "H_0: T1 coef >= T2 coef. p-value = " 1-normal(`sign_12'*sqrt(r(F)))
estadd scalar ftest5=1-normal(`sign_12'*sqrt(r(F)))
sum meanstre  if firm_group == 7
estadd scalar ymean = r(mean)
sum  meanstre  if firm_group == 7
estadd scalar ysd = r(sd)
estadd local Firm_FE "Yes"
estadd local Day_FE "Yes"
est store m9

reghdfe meanstre private_post public_post  ,absorb(id i.day##i.prov_id1) vce(cluster  city_id1)
test private_post=public_post
local sign_12=sign(_b[private_post]-_b[public_post])
display "H_0: T1 coef >= T2 coef. p-value = " 1-normal(`sign_12'*sqrt(r(F)))
estadd scalar ftest5=1-normal(`sign_12'*sqrt(r(F)))
sum meanstre  if firm_group == 7
estadd scalar ymean = r(mean)
local c=100/r(mean)
sum  meanstre if firm_group == 7
estadd scalar ysd = r(sd)
estadd local Firm_FE "Yes"
estadd local Prov_day_FE "Yes"
est store m10


use data/cod_rr,clear
bysort day prov_id1 pollutantcode:egen total_by_prov=mean(meanstre)
replace meanstre=. if meanstre== total_by_prov


reghdfe meanstre private_post public_post ,absorb(id day) vce(cluster  city_id1)
test private_post=public_post
local sign_12=sign(_b[private_post]-_b[public_post])
display "H_0: T1 coef >= T2 coef. p-value = " 1-normal(`sign_12'*sqrt(r(F)))
estadd scalar ftest5=1-normal(`sign_12'*sqrt(r(F)))
sum meanstre  if firm_group == 7
estadd scalar ymean = r(mean)
sum  meanstre  if firm_group == 7
estadd scalar ysd = r(sd)
estadd local Firm_FE "Yes"
estadd local Day_FE "Yes"
est store m11

reghdfe meanstre private_post public_post  ,absorb(id i.day##i.prov_id1) vce(cluster  city_id1)
test private_post=public_post
local sign_12=sign(_b[private_post]-_b[public_post])
display "H_0: T1 coef >= T2 coef. p-value = " 1-normal(`sign_12'*sqrt(r(F)))
estadd scalar ftest5=1-normal(`sign_12'*sqrt(r(F)))
sum meanstre  if firm_group == 7
estadd scalar ymean = r(mean)
local c=100/r(mean)
sum  meanstre if firm_group == 7
estadd scalar ysd = r(sd)
estadd local Firm_FE "Yes"
estadd local Prov_day_FE "Yes"
est store m12


esttab m1 m2 m3 m4 m5 m6 using result/TableA3.rtf,replace  varwidth(40) modelwidth(8)  nogap noconstant se label refcat(private_post "Panel A. Prefecture by Arm Cluster", nolabel)  nostar s(ftest5  ,fmt(%9.2f ) label("H0: T1<T2" )) nonotes nonum se(3) b(3) mtitles("(1a) Violation" "(1b) Violation" "(2a) SO2" "(2b) SO2"  "(3a) COD" "(3b) COD") title("Table A3. Robustness Checks using Alternative Clusters") 
esttab m7 m8 m9 m10 m11 m12 using result/TableA3.rtf,append varwidth(40) modelwidth(8) nogap noconstant se label refcat(private_post "Panel B. Prefecture Cluster", nolabel) nostar s(ftest5  ymean ysd Firm_FE Day_FE  Prov_day_FE N,fmt(%9.2f %9.3f %9.3f %9.0f  %9.0f  %9.0f  %9.0f) label("H0: T1<T2" "Control Mean"  "Control SD"  "Firm FE" "Day FE" "Province by Day FE" "Observations")) nomtitles nonotes nonum  se(3) b(3)


*-------------------------------------------------------------------------------
*Table A4. Robustness Checks using Aggregated Data
*-------------------------------------------------------------------------------
**Weekly
use data/violation_rr, clear
collapse (sum) count, by(week_pos id city_id1 firm_group)
gen post=(week>=20)
gen private_post=(post==1 & firm_group!=1 & firm_group!=7)
gen public_post=(post==1 & firm_group==1)
est clear
poi2hdfe count  private_post public_post, id1(id) id2(week_pos) cluster(city_id1)
test private_post=public_post
local sign_12=sign(_b[private_post]-_b[public_post])
display "H_0: T1 coef >= T2 coef. p-value = " 1-normal(`sign_12'*sqrt(r(chi2)))
estadd scalar ftest5=1-normal(`sign_12'*sqrt(r(chi2)))

sum count  if firm_group == 7
estadd scalar ymean = r(mean)
sum  count  if firm_group == 7
estadd scalar ysd = r(sd)
estadd local Firm_FE "Yes"
estadd local Week_FE "Yes"
est store m1

**Monthly

use data/violation_rr, clear

gen month=month(day)
gen year=year(day)
replace month=month+12 if year==2021
tab month
sort month
collapse (sum) count, by(month id firm_group city_id1)
gen post=(month>=5)
gen private_post=(post==1 & firm_group!=1 & firm_group!=7)
gen public_post=(post==1 & firm_group==1)

poi2hdfe count  private_post public_post, id1(id) id2(month) cluster(city_id1)
test private_post=public_post
local sign_12=sign(_b[private_post]-_b[public_post])
display "H_0: T1 coef >= T2 coef. p-value = " 1-normal(`sign_12'*sqrt(r(chi2)))
estadd scalar ftest5=1-normal(`sign_12'*sqrt(r(chi2)))

sum count  if firm_group == 7
estadd scalar ymean = r(mean)
sum  count  if firm_group == 7
estadd scalar ysd = r(sd)
estadd local Firm_FE "Yes"
estadd local Month_FE "Yes"
est store m2

label variable private_post "Private Appeals (T1*Post)"
label variable public_post "Public Appeals (T2*Post)"

esttab m1 m2 using result/TableA4.rtf,replace varwidth(40) modelwidth(8) nogap onecell noconstant se label nostar s(ftest5  ymean ysd Firm_FE Week_FE  Month_FE  Prov_week_FE  Prov_month_FE N,fmt(%9.3f %9.3f %9.3f %9.0f  %9.0f  %9.0f  %9.0f) label("H0: T1<T2" "Control Mean"  "Control SD"  "Firm FE" "Week FE"  "Month FE" "Province by Week FE" "Province by Month FE"  "Observations"))  nonotes nonumbers  mtitles("(1a) Violation" "(1b) Violation") title("Table A4. Robustness Checks using Aggregated Data") b(3) se(3) 


*-------------------------------------------------------------------------------
*Table A5. Pollution Appeals and Air Flow
*-------------------------------------------------------------------------------
use data/flow_data,clear
bysort day prov_id1 :egen total_by_prov=mean(lrevisedavgflow)
replace  lrevisedavgflow=. if lrevisedavgflow==total_by_prov

reghdfe lrevisedavgflow private_post public_post,absorb(id day) vce(cluster city_id1 week_pos)
test private_post=public_post
local sign_12=sign(_b[private_post]-_b[public_post])
display "H_0: T1 coef >= T2 coef. p-value = " 1-normal(`sign_12'*sqrt(r(F)))
estadd scalar ftest5=1-normal(`sign_12'*sqrt(r(F)))
sum lrevisedavgflow  if firm_group == 7
estadd scalar ymean = r(mean)
sum  lrevisedavgflow  if firm_group == 7
estadd scalar ysd = r(sd)
estadd local Firm_FE "Yes"
estadd local Day_FE "Yes"
est store m1

reghdfe lrevisedavgflow private_post public_post,absorb(id i.day##i.prov_id1) vce(cluster city_id1 week_pos)
test private_post=public_post
local sign_12=sign(_b[private_post]-_b[public_post])
display "H_0: T1 coef >= T2 coef. p-value = " 1-normal(`sign_12'*sqrt(r(F)))
estadd scalar ftest5=1-normal(`sign_12'*sqrt(r(F)))
sum lrevisedavgflow if firm_group == 7
estadd scalar ymean = r(mean)
sum  lrevisedavgflow  if firm_group == 7
estadd scalar ysd = r(sd)
estadd local Firm_FE "Yes"
estadd local Prov_day_FE "Yes"
est store m2


reghdfe lrevisedavgflow info_gov_post web12369_post phone12369_post info_firm_post call_both_post weibo_post,absorb(id day) vce(cluster city_id1 week_pos)
test info_gov_post=web12369_post=phone12369_post=info_firm_post
display "H_0: T1A=T1B=T1C=T1D p-value = " r(p)
estadd scalar ftest =  r(p)
sum lrevisedavgflow if firm_group == 7
estadd scalar ymean = r(mean)
sum  lrevisedavgflow if firm_group == 7
estadd scalar ysd = r(sd)
estadd local Firm_FE "Yes"
estadd local Day_FE "Yes"
est store m3

reghdfe lrevisedavgflow  info_gov_post  web12369_post  phone12369_post info_firm_post  call_both_post weibo_post ,absorb(id i.day##i.prov_id1) vce(cluster city_id1 week_pos)
test info_gov_post=web12369_post=phone12369_post=info_firm_post
display "H_0: T1A=T1B=T1C=T1D p-value = " r(p)
estadd scalar ftest =  r(p)
sum lrevisedavgflow  if firm_group == 7
estadd scalar ymean = r(mean)
sum lrevisedavgflow  if firm_group == 7
estadd scalar ysd = r(sd)
estadd local Firm_FE "Yes"
estadd local Prov_day_FE "Yes"
est store m4

esttab m1 m2 using result/TableA5.rtf,replace varwidth(40) modelwidth(8) nogap onecell noconstant se label nostar refcat(private_post "Panel A. Impacts of Private and Public Appeals", nolabel) s(ftest5  ,fmt(%9.2f) label("H0: T1<T2" ))  title("Table A5. Pollution Appeals and Air Flow") nonotes noobs mtitles("(1a) log(Flow)" "(1b) log(Flow)")  nonumbers b(3) se(3) 
esttab m3 m4 using result/TableA5.rtf,append varwidth(40) modelwidth(8) nogaps onecell noconstant se label nostar refcat(info_gov_post "Panel B. Impacts of the Sub-Treatments" , nolabel)  s(ftest ymean ysd Firm_FE Day_FE  Prov_day_FE N,fmt(%9.2f %9.3f %9.3f %9.0f  %9.0f  %9.0f  %9.0f) label("H0: T1A=T1B=T1C=T1D" "Control Mean"  "Control SD"  "Firm FE" "Day FE" "Province by Day FE" "Observations" ))  nonotes nomtitles  nonumbers b(3) se(3) 


*-------------------------------------------------------------------------------
*Table A6. Pollution Appeals and Firm Violations / Emission Concentrations by Arms
*-------------------------------------------------------------------------------
use data/violation_rr,clear
est clear
reghdfe count info_gov_post web12369_post phone12369_post info_firm_post call_both_post weibo_post,absorb(id day) vce(cluster city_id1 week_pos)
test info_gov_post=web12369_post=phone12369_post=info_firm_post
display "H_0: T1A=T1B=T1C=T1D p-value = " r(p)
estadd scalar ftest =  r(p)
sum count  if firm_group == 7
estadd scalar ymean = r(mean)
sum  count  if firm_group == 7
estadd scalar ysd = r(sd)
estadd local Firm_FE "Yes"
estadd local Day_FE "Yes"
est store m1

reghdfe count info_gov_post  web12369_post  phone12369_post info_firm_post  call_both_post  weibo_post ,absorb(id i.day##i.prov_id1)  vce(cluster city_id1 week_pos)
test info_gov_post=web12369_post=phone12369_post=info_firm_post
display "H_0: T1A=T1B=T1C=T1D p-value = " r(p)
estadd scalar ftest =  r(p)
sum count  if firm_group == 7
estadd scalar ymean = r(mean)
sum  count  if firm_group == 7
estadd scalar ysd = r(sd)
estadd local Firm_FE "Yes"
estadd local Prov_day_FE "Yes"
est store m2

use data/so2_rr,clear
bysort day prov_id1 pollutantcode:egen total_by_prov=mean(meanstre)
replace meanstre=. if meanstre== total_by_prov

reghdfe meanstre info_gov_post web12369_post phone12369_post info_firm_post call_both_post weibo_post ,absorb(id day) vce(cluster city_id1 week_pos)
test info_gov_post=web12369_post=phone12369_post=info_firm_post
display "H_0: T1A=T1B=T1C=T1D p-value = " r(p)
estadd scalar ftest =  r(p)
sum meanstre  if firm_group == 7
estadd scalar ymean = r(mean)
sum  meanstre  if firm_group == 7
estadd scalar ysd = r(sd)
estadd local Firm_FE "Yes"
estadd local Day_FE "Yes"
est store m3

reghdfe meanstre  info_gov_post web12369_post phone12369_post info_firm_post call_both_post weibo_post,absorb(id i.day##i.prov_id1) vce(cluster city_id1 week_pos)
test info_gov_post=web12369_post=phone12369_post=info_firm_post
display "H_0: T1A=T1B=T1C=T1D p-value = " r(p)
estadd scalar ftest =  r(p)
sum meanstre  if firm_group == 7
estadd scalar ymean = r(mean)
sum  meanstre  if firm_group == 7
estadd scalar ysd = r(sd)
estadd local Firm_FE "Yes"
estadd local Prov_day_FE "Yes"
est store m4


use data/cod_rr,clear
bysort day prov_id1 pollutantcode:egen total_by_prov=mean(meanstre)
replace meanstre=. if meanstre== total_by_prov

reghdfe meanstre info_gov_post web12369_post phone12369_post info_firm_post call_both_post weibo_post ,absorb(id day) vce(cluster city_id1 week_pos)
test info_gov_post=web12369_post=phone12369_post=info_firm_post
display "H_0: T1A=T1B=T1C=T1D p-value = " r(p)
estadd scalar ftest =  r(p)
sum meanstre  if firm_group == 7
estadd scalar ymean = r(mean)
sum meanstre  if firm_group == 7
estadd scalar ysd = r(sd)
estadd local Firm_FE "Yes"
estadd local Day_FE "Yes"
est store m5

reghdfe meanstre  info_gov_post web12369_post phone12369_post info_firm_post call_both_post weibo_post,absorb(id i.day##i.prov_id1) vce(cluster city_id1 week_pos)
test info_gov_post=web12369_post=phone12369_post=info_firm_post
display "H_0: T1A=T1B=T1C=T1D p-value = " r(p)
estadd scalar ftest =  r(p)
sum meanstre  if firm_group == 7
estadd scalar ymean = r(mean)
sum  meanstre if firm_group == 7
estadd scalar ysd = r(sd)
estadd local Firm_FE "Yes"
estadd local Prov_day_FE "Yes"
est store m6

esttab m1 m2 m3 m4 m5 m6 using result/TableA6.rtf,replace varwidth(40) modelwidth(8) nogap onecell noconstant se label nostar s(ftest  ymean ysd Firm_FE Day_FE  Prov_day_FE N,fmt(%9.2f %9.3f %9.3f %9.0f  %9.0f  %9.0f  %9.0f) label("H0: T1A=T1B=T1C=T1D"  "Control Mean"  "Control SD"  "Firm FE" "Day FE" "Province by Day FE" "Observations" )) nonotes nonumbers mtitles("(1a) Violation" "(1b) Violation" "(2a) SO2" "(2b) SO2"  "(3a) COD" "(3b) COD") title("Table A6. Pollution Appeals and Firm Violations and Emission Concentrations by Arms") b(3) se(3) 

*-------------------------------------------------------------------------------
*Table A7_a. Pre-Experiment Violations and Political Incentives
*-------------------------------------------------------------------------------
est clear
*A month before
use data/pre_violation,clear
label variable incentive "Strong"
est clear
reg pre_1month incentive,cluster(city_id1)
sum pre_1month if incentive==0 
estadd scalar ymean = r(mean)
sum pre_1month if incentive==0 
estadd scalar ysd = r(sd)
est store m1

*Three months before
reg pre_3month incentive,cluster(city_id1)
sum pre_3month if incentive==0 
estadd scalar ymean = r(mean)
sum pre_3month if incentive==0 
estadd scalar ysd = r(sd)
est store m2

esttab  m1 m2  using result/TableA7_a.rtf,replace varwidth(40) modelwidth(8) nogap onecell noconstant se label nostar s(ymean ysd Arm_FE N,fmt(%9.3f %9.3f %9.3f %9.0f  %9.0f  %9.0f  %9.0f) label("Control Mean" "Control SD" "Province FE"  "Observations"))  nonotes nonumbers  mtitles("(1a) Pre-treatment Violations (one month prior)" "(1b) Pre-treatment Violations (three months prior)") title("Table A7. Pre-Experiment Violations and Political Incentives") b(3) se(3) 


*-------------------------------------------------------------------------------
*Table A7_b. Violations and Political Incentives
*-------------------------------------------------------------------------------
est clear
use data/violation_rr,clear

gen private_post_strong=private_post*incentive
gen public_post_strong=public_post*incentive
gen post_strong=post*incentive

label variable private_post_strong "Private Appeals (T1*Post)*Strong"
label variable public_post_strong "Public Appeals (T2*Post)*Strong"
label variable post_strong "Post*Strong"

 
reghdfe count private_post_strong public_post_strong private_post public_post post_strong ,absorb(id i.day##i.prov_id1) vce(cluster city_id1 week_pos)
estadd local Firm_FE "Yes"
estadd local Prov_day_FE "Yes"
est store m1


use data/so2_rr,clear
gen private_post_strong=private_post*incentive
gen public_post_strong=public_post*incentive
gen post_strong=post*incentive

label variable private_post_strong "Private Appeals (T1*Post)*Strong"
label variable public_post_strong "Public Appeals (T2*Post)*Strong"
label variable post_strong "Post*Strong"

reghdfe meanstre private_post_strong public_post_strong private_post public_post post_strong ,absorb(id i.day##i.prov_id1) vce(cluster city_id1 week_pos)
estadd local Firm_FE "Yes"
estadd local Prov_day_FE "Yes"
est store m2

use data/cod_rr,clear
gen private_post_strong=private_post*incentive
gen public_post_strong=public_post*incentive
gen post_strong=post*incentive

label variable private_post_strong "Private Appeals (T1*Post)*Strong"
label variable public_post_strong "Public Appeals (T2*Post)*Strong"
label variable post_strong "Post*Strong"
reghdfe meanstre private_post_strong public_post_strong private_post public_post post_strong ,absorb(id i.day##i.prov_id1) vce(cluster city_id1 week_pos)
estadd local Firm_FE "Yes"
estadd local Prov_day_FE "Yes"
est store m3

esttab m1 m2 m3 using result/TableA7_b.rtf,replace varwidth(40) modelwidth(8) nogap onecell noconstant se label nostar s(Firm_FE Prov_day_FE N,label("Firm FE" "Province by Day FE" "Observations" ) fmt(%9.3f %9.3f %9.0f)) nonotes nonumbers mtitles("(1) Violation" "(2) SO2" "(3) COD" ) title("Table A8. Violations and Political Incentives") b(3) se(3)

*-------------------------------------------------------------------------------
*Table A8. Social Media Publicity and Firm Violations
*-------------------------------------------------------------------------------
use data/promotion_data,clear
label variable promotion "1st Violation Received Promoted Weibo Appeal"
label variable total_pre "Pre-violations"
est clear
reghdfe vio_total promotion total_pre,absorb(month) vce(cluster city)
sum vio_total if promotion==0
estadd scalar ymean=r(mean)
sum vio_total if promotion==0 
estadd scalar ysd=r(sd)
estadd local Month_FE "Yes"
est store m1
reghdfe vio_total  promotion total_pre,absorb(prov month) vce(cluster city)
sum vio_total if promotion==0 
estadd scalar ymean=r(mean)
sum vio_total if promotion==0 
estadd scalar ysd=r(sd)
estadd local Month_FE "Yes"
estadd local Province_FE "Yes"
est store m2

reghdfe vio promotion total_pre ,absorb(month) vce(cluster city)
sum vio if promotion==0
estadd scalar ymean=r(mean)
sum vio if promotion==0 
estadd scalar ysd=r(sd)
estadd local Month_FE "Yes"
est store m3
reghdfe vio promotion  total_pre,absorb(prov month) vce(cluster city)
sum vio if promotion==0 
estadd scalar ymean=r(mean)
sum vio if promotion==0 
estadd scalar ysd=r(sd)
estadd local Month_FE "Yes"
estadd local Province_FE "Yes"
est store m4

esttab m1 m2 m3 m4 using result/TableA8.rtf,replace varwidth(40) modelwidth(8) nogap onecell noconstant se label nostar s( ymean ysd Month_FE Province_FE N,fmt(%9.3f %9.3f %9.0f %9.0f %9.0f ) label("Control Mean" "Control SD" "Month FE" "Province FE" "Observations")) nonotes nonumbers  mtitles("(1a) Total violations" "(1b) Total violations" "(2a) Any future violation" "(2b) Any future violation" ) title("Table A8. Social Media Publicity and Firm Violations") b(3) se(3)

*-------------------------------------------------------------------------------
*Table A9. Impacts on Other Citizen Appeals
*-------------------------------------------------------------------------------
use data/citizen_data,clear
est clear
reghdfe count12369  private_post public_post ,absorb(id day) vce(cluster city_id1 week_pos)
test private_post=public_post
local sign_12=sign(_b[private_post]-_b[public_post])
display "H_0: T1 coef >= T2 coef. p-value = " 1-normal(`sign_12'*sqrt(r(F)))
estadd scalar ftest5=1-normal(`sign_12'*sqrt(r(F)))
sum  count12369  if firm_group == 7
estadd scalar ymean = r(mean)
sum   count12369  if firm_group == 7
estadd scalar ysd = r(sd)
estadd local Firm_FE "Yes"
estadd local Day_FE "Yes"
est store m1

reghdfe count12369  private_post public_post ,absorb(id i.day##i.prov_id1) vce(cluster city_id1 week_pos)
test private_post=public_post
local sign_12=sign(_b[private_post]-_b[public_post])
display "H_0: T1 coef >= T2 coef. p-value = " 1-normal(`sign_12'*sqrt(r(F)))
estadd scalar ftest5=1-normal(`sign_12'*sqrt(r(F)))
sum  count12369  if firm_group == 7
estadd scalar ymean = r(mean)
sum  count12369 if firm_group == 7
estadd scalar ysd = r(sd)
estadd local Firm_FE "Yes"
estadd local Prov_day_FE "Yes"
est store m2

reghdfe count12369 info_gov_post web12369_post phone12369_post info_firm_post call_both_post weibo_post ,absorb(id day) vce(cluster city_id1 week_pos)
test info_gov_post=web12369_post=phone12369_post=info_firm_post
display "H_0: T1A=T1B=T1C=T1D p-value = " r(p)
estadd scalar ftest =  r(p)
sum  count12369  if firm_group == 7
estadd scalar ymean = r(mean)
sum  count12369  if firm_group == 7
estadd scalar ysd = r(sd)
estadd local Firm_FE "Yes"
estadd local Day_FE "Yes"
est store m3

reghdfe count12369  info_gov_post  web12369_post  phone12369_post info_firm_post call_both_post weibo_post ,absorb(id i.day##i.prov_id1) vce(cluster  city_id1 week_pos)
test info_gov_post=web12369_post=phone12369_post=info_firm_post
display "H_0: T1A=T1B=T1C=T1D p-value = " r(p)
estadd scalar ftest =  r(p)
sum count12369 if firm_group == 7
estadd scalar ymean = r(mean)
sum count12369 if firm_group == 7
estadd scalar ysd = r(sd)
estadd local Firm_FE "Yes"
estadd local Prov_day_FE "Yes"
est store m4

esttab m1 m2 using result/TableA9.rtf,replace varwidth(40) modelwidth(8) nogap onecell noconstant se label nostar refcat(   private_post "Panel A. Impacts of Private and Public Appeals", nolabel)  s(ftest5  ,fmt(%9.2f) label("H0: T1<T2" )) title("Table A9. Impacts on Other Citizen Appeals") nonotes noobs mtitles("(1a) Other Citizen Appeals" "(1b) Other Citizen Appeals")  nonumbers b(4) se(4) 
esttab m3 m4 using result/TableA9.rtf,append varwidth(40) modelwidth(8) nogaps onecell noconstant se label nostar refcat(info_gov_post  "Panel B. Impacts of the Sub-Treatments" , nolabel) s(ftest ymean ysd Firm_FE Day_FE  Prov_day_FE N,fmt(%9.2f %9.3f %9.3f %9.0f  %9.0f  %9.0f  %9.0f) label("H0: T1A=T1B=T1C=T1D" "Control Mean"  "Control SD"  "Firm FE" "Day FE" "Province by Day FE" "Observations" ))  nonotes nomtitles  nonumbers b(4) se(4) 



*-------------------------------------------------------------------------------
*Table A10. Social Media Publicity and Other Citizen Appeals
*-------------------------------------------------------------------------------
use data/citizen_promotion,clear
est clear
reghdfe count12369  random_like,absorb(month) 
sum count12369 if random_like == 0
estadd scalar ymean = r(mean)
sum count12369  if random_like == 0 
estadd scalar ysd = r(sd)
estimates store m1
reghdfe count12369  random_like,absorb(month province) 
sum count12369 if random_like == 0
estadd scalar ymean = r(mean)
sum count12369  if random_like == 0 
estadd scalar ysd = r(sd)
estimates store m2
estadd local Month_FE "Yes", replace : m1 m2 
estadd local Prov_FE "Yes", replace : m2

esttab m1 m2 using  result/TableA10.rtf,replace   modelwidth(6)  nogap  noconstant se label nostar s(ymean ysd Month_FE Prov_FE  N, label("Control Mean"  "Control SD"  "Day FE" "Province FE"  "Observations" )  fmt(%9.3f %9.3f %9.3f %9.3f %9.0f)) mtitles( "(1a) Other Citizen Appeals"  "(1b) Other Citizen Appeals")  title("Table A10. Social Media Publicity and Other Citizen Appeals") nonotes nonumbers se(3) b(3)


*-------------------------------------------------------------------------------
*Table A11. Effects of Multiple Private Appeals
*-------------------------------------------------------------------------------
use data/private_appeals_so2,clear
drop if province_code==.
label variable multi "Multiple Appeals"
label variable basecons "Baseline Concentration"

reghdfe diffcons multi basecons,absorb(date province_code)  
sum  diffcons if multi == 0
estadd scalar ymean = r(mean)
sum diffcons if multi == 0
estadd scalar ysd = r(sd)
estadd local Day_FE "Yes"
estadd local Prov_FE "Yes"
est store m1

reghdfe diffvio multi  basecons,absorb(date province_code) 
sum   diffvio if multi == 0
estadd scalar ymean = r(mean)
sum diffvio if multi == 0
estadd scalar ysd = r(sd)
estadd local Day_FE "Yes"
estadd local Prov_FE "Yes"
est store m2

use data/private_appeals_cod,clear
label variable multi "Multiple Appeals"
label variable basecons "Baseline Concentration"

reghdfe diffcons multi basecons,absorb(date province_code) 
sum  diffcons if multi == 0
estadd scalar ymean = r(mean)
sum diffcons if multi == 0
estadd scalar ysd = r(sd)
estadd local Day_FE "Yes"
estadd local Prov_FE "Yes"
est store m3

reghdfe diffvio multi  basecons,absorb(date province_code)
sum   diffvio if multi == 0
estadd scalar ymean = r(mean)
sum diffvio if multi == 0
estadd scalar ysd = r(sd)
estadd local Day_FE "Yes"
estadd local Prov_FE "Yes"
est store m4

esttab m1 m2 m3 m4 using result/TableA11.rtf,replace varwidth(40) modelwidth(8) nogap onecell noconstant se label nostar mtitles("SO2 Concentration Diff"  "SO2 Violation Diff"  "COD Concentration Diff"  "COD Violation Diff")  s( ymean ysd  Day_FE  Prov_FE N, fmt( %9.3f %9.3f %9.0f %9.0f %9.0f) label( "Control Mean"  "Control SD"  "Day FE"  "Province FE" "Observations" ))  title("Table A11. Effects of Multiple Private Appeals") se(3) b(3)

*-------------------------------------------------------------------------------
*Table A12. Pollution Appeals and Abnormal Concentrations
*-------------------------------------------------------------------------------
use data/abnormal_data,clear
est clear
reghdfe abnormal_hour private_post public_post ,absorb(id day) vce(cluster city_id1 week_pos)
test private_post=public_post
local sign_12=sign(_b[private_post]-_b[public_post])
display "H_0: T1 coef >= T2 coef. p-value = " 1-normal(`sign_12'*sqrt(r(F)))
estadd scalar ftest5=1-normal(`sign_12'*sqrt(r(F)))
sum abnormal_hour  if firm_group == 7
estadd scalar ymean = r(mean)
sum abnormal_hour if firm_group == 7
estadd scalar ysd = r(sd)
estadd local Firm_FE "Yes"
estadd local Day_FE "Yes"
est store m1

reghdfe abnormal_hour private_post public_post  ,absorb(id i.day##i.prov_id1) vce(cluster  city_id1 week_pos)
test private_post=public_post
local sign_12=sign(_b[private_post]-_b[public_post])
display "H_0: T1 coef >= T2 coef. p-value = " 1-normal(`sign_12'*sqrt(r(F)))
estadd scalar ftest5=1-normal(`sign_12'*sqrt(r(F)))
sum abnormal_hour if firm_group == 7
estadd scalar ymean = r(mean)
local c=100/r(mean)
sum  abnormal_hour if firm_group == 7
estadd scalar ysd = r(sd)
estadd local Firm_FE "Yes"
estadd local Prov_day_FE "Yes"
est store m2

reghdfe abnormal_hour info_gov_post web12369_post phone12369_post info_firm_post call_both_post weibo_post ,absorb(id day) vce(cluster city_id1 week_pos)
test info_gov_post=web12369_post=phone12369_post=info_firm_post
display "H_0: T1A=T1B=T1C=T1D p-value = " r(p)
estadd scalar ftest =  r(p)
sum abnormal_hour  if firm_group == 7
estadd scalar ymean = r(mean)
sum  abnormal_hour  if firm_group == 7
estadd scalar ysd = r(sd)
estadd local Firm_FE "Yes"
estadd local Day_FE "Yes"
est store m3


reghdfe abnormal_hour  info_gov_post web12369_post phone12369_post info_firm_post call_both_post weibo_post,absorb(id i.day##i.prov_id1) vce(cluster city_id1 week_pos)
test info_gov_post=web12369_post=phone12369_post=info_firm_post
display "H_0: T1A=T1B=T1C=T1D p-value = " r(p)
estadd scalar ftest =  r(p)
sum abnormal_hour if firm_group == 7
estadd scalar ymean = r(mean)
sum  abnormal_hour  if firm_group == 7
estadd scalar ysd = r(sd)
estadd local Firm_FE "Yes"
estadd local Prov_day_FE "Yes"
est store m4

reghdfe abnormal_con private_post public_post ,absorb(id day) vce(cluster city_id1 week_pos)
test private_post=public_post
local sign_12=sign(_b[private_post]-_b[public_post])
display "H_0: T1 coef >= T2 coef. p-value = " 1-normal(`sign_12'*sqrt(r(F)))
estadd scalar ftest5=1-normal(`sign_12'*sqrt(r(F)))
sum abnormal_con  if firm_group == 7
estadd scalar ymean = r(mean)
sum  abnormal_con  if firm_group == 7
estadd scalar ysd = r(sd)
estadd local Firm_FE "Yes"
estadd local Day_FE "Yes"
est store m5

reghdfe abnormal_con private_post public_post  ,absorb(id i.day##i.prov_id1) vce(cluster  city_id1 week_pos)
test private_post=public_post
local sign_12=sign(_b[private_post]-_b[public_post])
display "H_0: T1 coef >= T2 coef. p-value = " 1-normal(`sign_12'*sqrt(r(F)))
estadd scalar ftest5=1-normal(`sign_12'*sqrt(r(F)))
sum abnormal_con if firm_group == 7
estadd scalar ymean = r(mean)
local c=100/r(mean)
sum  abnormal_con if firm_group == 7
estadd scalar ysd = r(sd)
estadd local Firm_FE "Yes"
estadd local Prov_day_FE "Yes"
est store m6


reghdfe abnormal_con info_gov_post web12369_post phone12369_post info_firm_post call_both_post weibo_post ,absorb(id day) vce(cluster city_id1 week_pos)
test info_gov_post=web12369_post=phone12369_post=info_firm_post
display "H_0: T1A=T1B=T1C=T1D p-value = " r(p)
estadd scalar ftest =  r(p)
sum abnormal_con if firm_group == 7
estadd scalar ymean = r(mean)
sum abnormal_con if firm_group == 7
estadd scalar ysd = r(sd)
estadd local Firm_FE "Yes"
estadd local Day_FE "Yes"
est store m7

reghdfe abnormal_con  info_gov_post web12369_post phone12369_post info_firm_post call_both_post weibo_post,absorb(id i.day##i.prov_id1) vce(cluster city_id1 week_pos)
test info_gov_post=web12369_post=phone12369_post=info_firm_post
display "H_0: T1A=T1B=T1C=T1D p-value = " r(p)
estadd scalar ftest =  r(p)
sum abnormal_con if firm_group == 7
estadd scalar ymean = r(mean)
sum  abnormal_con if firm_group == 7
estadd scalar ysd = r(sd)
estadd local Firm_FE "Yes"
estadd local Prov_day_FE "Yes"
est store m8

esttab m1 m2 m5 m6  using result/TableA12.rtf,replace varwidth(40) modelwidth(8) nogap onecell noconstant se label nostar refcat( private_post "Panel A. Impacts of Private and Public Appeals", nolabel)   s(ftest5 ,fmt(%9.2f) label("H0: T1<T2" ))  title("Table A12. Pollution Appeals and Abnormal Concentrations") nonotes noobs mtitles("(1a) CEMS Operated < 20 Hours in a Day" "(1b) CEMS Operated < 20 Hours in a Day"  "(2a) Abnormally Low Recorded Concentration" "(2b) Abnormally Low Recorded Concentration")  nonumbers b(3) se(3) 
esttab m3 m4 m7 m8 using result/TableA12.rtf,append varwidth(40) modelwidth(8) nogaps onecell noconstant se label nostar refcat(info_gov_post  "Panel B. Impacts of the Sub-Treatments", nolabel) s(ftest ymean ysd Firm_FE Day_FE Prov_day_FE N,fmt(%9.2f %9.3f %9.3f %9.0f  %9.0f  %9.0f  %9.0f) label("H0: T1A=T1B=T1C=T1D" "Control Mean"  "Control SD"  "Firm FE" "Day FE" "Province by Day FE" "Observations" ))  nonotes nomtitles  nonumbers b(3) se(3) 


*-------------------------------------------------------------------------------
*Table A13. Threats and Government Responsiveness
*-------------------------------------------------------------------------------
use data/private_data,clear
est clear
reghdfe response upper media,absorb(month)
sum response  if  upper==0 & media==0 
estadd scalar ymean = r(mean)
sum response if  upper==0 & media==0 
estadd scalar ysd = r(sd)
estimates store m1
reghdfe response upper media,absorb(month provinceid)
sum response  if  upper==0 & media==0 
estadd scalar ymean = r(mean)
sum response if  upper==0 & media==0 
estadd scalar ysd = r(sd)
estimates store m2
reghdfe response_l upper media,absorb(month)
sum response_l if  upper==0 & media==0 
estadd scalar ymean = r(mean)
sum response_l if  upper==0 & media==0 
estadd scalar ysd = r(sd)
estimates store m3
reghdfe response_l upper media,absorb(month provinceid)
sum response_l if  upper==0 & media==0 
estadd scalar ymean = r(mean)
sum response_l if  upper==0 & media==0 
estadd scalar ysd = r(sd)
estimates store m4
reghdfe  monitor  upper media,absorb(month)
sum monitor if  upper==0 & media==0 
estadd scalar ymean = r(mean)
sum monitor if  upper==0 & media==0 
estadd scalar ysd = r(sd)
estimates store m5
reghdfe  monitor  upper media,absorb(month provinceid)
sum monitor  if  upper==0 & media==0 
estadd scalar ymean = r(mean)
sum monitor if  upper==0 & media==0 
estadd scalar ysd = r(sd)
estimates store m6
estadd local Month_FE "Yes", replace : m1 m2 m3 m4 m5 m6
estadd local Prov_FE "Yes", replace : m2 m4 m6
esttab m1 m2 m3 m4 m5 m6 using result/TableA13.rtf,replace   modelwidth(6)  nogap  noconstant se label nostar s(ymean ysd Month_FE Prov_FE  N ,fmt(%9.2f %9.2f  %9.0f  %9.0f %9.0f) label("Control Mean"  "Control SD" "Month FE" "Province FE"  "Observations" )) mtitles("(1a) Whether Respond" "(1b) Whether Respond" "(2a) Response Length" "(2b) Response Length"  "(3a) Onsite Audit"  "(3b)Onsite Audit")  title("Table A13. Threats and Government Responsiveness") nonotes nonotes nonumbers b(2) se(2) 



*-------------------------------------------------------------------------------
*Table A14. Treatment Effects of Appeals
*-------------------------------------------------------------------------------
est clear
use data/violation_rr,clear
sort id appeal
replace appeal=appeal[_n-1] if id==id[_n-1]
replace appeal=0 if appeal==.
replace appeal=0 if post==0
gen private_appeal=(appeal==1 & private==1)
gen public_appeal=(appeal==1 & public==1)


ivreghdfe count (private_appeal public_appeal=private_post public_post), absorb(id day) cluster(city_id1 week_pos) first savefprefix(fs1_) 
test private_appeal=public_appeal
local sign_12=sign(_b[private_appeal]-_b[public_appeal])
estadd scalar ftest5=1-normal(`sign_12'*sqrt(r(F)))
estadd local Firm_FE "Yes"
estadd local Day_FE "Yes"

local rkfstat = e(rkf)
local wdstat = e(widstat)

sum count if firm_group==7
estadd scalar ymean=r(mean)
sum count if firm_group==7
estadd scalar ysd=r(sd)
est store m1


preserve
estimates restore fs1_private_appeal
estadd local Firm_FE "Yes"
estadd local Day_FE "Yes"
estadd scalar RFKstat = `rkfstat'
estadd scalar WDstat = `wdstat'
estimates store fs1_private_appeal

estimates restore fs1_public_appeal
estadd local Firm_FE "Yes"
estadd local Day_FE "Yes"
estadd scalar RFKstat = `rkfstat'
estadd scalar WDstat = `wdstat'
estimates store fs1_public_appeal
restore

ivreghdfe count (private_appeal public_appeal=private_post public_post),absorb(id i.day##i.prov_id1) cluster(city_id1 week_pos) first savefprefix(fs2_)

test private_appeal=public_appeal 
local sign_12=sign(_b[private_appeal ]-_b[public_appeal])
estadd scalar ftest5=1-normal(`sign_12'*sqrt(r(F)))
estadd local Firm_FE "Yes"
estadd local Prov_day_FE "Yes"
local rkfstat = e(rkf)
local wdstat = e(widstat)


sum count if firm_group==7
estadd scalar ymean=r(mean)
sum count if firm_group==7
estadd scalar ysd=r(sd)
est store m2

preserve
estimates restore fs2_private_appeal
estadd local Firm_FE "Yes"
estadd local Prov_day_FE "Yes"
estadd scalar RFKstat = `rkfstat'
estadd scalar WDstat = `wdstat'
estimates store fs2_private_appeal

estimates restore fs2_public_appeal
estadd local Firm_FE "Yes"
estadd local Prov_day_FE "Yes"
estadd scalar RFKstat = `rkfstat'
estadd scalar WDstat = `wdstat'
estimates store fs2_public_appeal
restore

use data/so2_rr,clear
sort id appeal
replace appeal=appeal[_n-1] if id==id[_n-1]
replace appeal=0 if appeal==.
replace appeal=0 if post==0
gen private_appeal=(appeal==1 & private==1)
gen public_appeal=(appeal==1 & public==1)

ivreghdfe meanstre  (private_appeal public_appeal=private_post public_post),absorb(id day) cluster(city_id1 week_pos) 
test private_appeal=public_appeal
local sign_12=sign(_b[private_appeal]-_b[public_appeal])
estadd scalar ftest5=1-normal(`sign_12'*sqrt(r(F)))

sum meanstre if firm_group==7
estadd scalar ymean=r(mean)
sum meanstre if firm_group==7
estadd scalar ysd=r(sd)
estadd local Firm_FE "Yes"
estadd local Day_FE "Yes"
est store m3

ivreghdfe meanstre  (private_appeal public_appeal=private_post public_post),absorb(id i.day##i.prov_id1) cluster(city_id1 week_pos)
test private_appeal=public_appeal 
local sign_12=sign(_b[private_appeal ]-_b[public_appeal])
estadd scalar ftest5=1-normal(`sign_12'*sqrt(r(F)))

sum meanstre if firm_group==7
estadd scalar ymean=r(mean)
sum meanstre if firm_group==7
estadd scalar ysd=r(sd)
estadd local Firm_FE "Yes"
estadd local Prov_day_FE "Yes"
est store m4


use data/cod_rr,clear
sort id appeal
replace appeal=appeal[_n-1] if id==id[_n-1]
replace appeal=0 if appeal==.
replace appeal=0 if post==0
gen private_appeal=(appeal==1 & private==1)
gen public_appeal=(appeal==1 & public==1)

ivreghdfe meanstre  (private_appeal public_appeal=private_post public_post),absorb(id day) cluster(city_id1 week_pos) 
test private_appeal=public_appeal
local sign_12=sign(_b[private_appeal]-_b[public_appeal])
estadd scalar ftest5=1-normal(`sign_12'*sqrt(r(F)))

sum meanstre if firm_group==7
estadd scalar ymean=r(mean)
sum meanstre if firm_group==7
estadd scalar ysd=r(sd)
estadd local Firm_FE "Yes"
estadd local Day_FE "Yes"
est store m5

ivreghdfe meanstre (private_appeal public_appeal=private_post public_post),absorb(id i.day##i.prov_id1) cluster(city_id1 week_pos) 
test private_appeal=public_appeal 
local sign_12=sign(_b[private_appeal ]-_b[public_appeal])
estadd scalar ftest5=1-normal(`sign_12'*sqrt(r(F)))

sum meanstre if firm_group==7
estadd scalar ymean=r(mean)
sum meanstre if firm_group==7
estadd scalar ysd=r(sd)
estadd local Firm_FE "Yes"
estadd local Prov_day_FE "Yes"
est store m6


* first-stage
esttab fs1_private_appeal fs1_public_appeal fs2_private_appeal fs2_public_appeal using result/TableA14_a.rtf, replace stats(Firm_FE Day_FE Prov_day_FE RFKstat WDstat N, fmt(%9.2f %9.2f %9.2f %9.2f %9.2f %9.0f) labels("Firm FE" "Day FE" "Province by Day FE" "Kleibergen-Paap rk" "Wald F statistic" "Observations")) nostar nonotes nonumbers mtitles("(1a) Private Appeal" "(1b) Public Appeal" "(2a) Private Appeal" "(2b) Public Appeal" ) title("Table A14. Treatment Effects of Appeals")  b(3) se(3) 


esttab m1 m2 m3 m4 m5 m6 using result/TableA14_b.rtf,replace varwidth(40) modelwidth(8) nogap onecell noconstant se label nostar s(ftest5  ymean ysd Firm_FE Day_FE  Prov_day_FE N,fmt(%9.2f %9.3f %9.3f %9.0f  %9.0f  %9.0f  %9.0f) label("H0: T1<T2" "Control Mean"  "Control SD"  "Firm FE" "Day FE" "Province by Day FE" "Observations"))  nonotes nonumbers mtitles("(1a) Violations" "(1b) Violations" "(2a) SO2" "(2b) SO2" "(3a) COD" "(3b) COD" ) title("Table A14. Treatment Effects of Appeals")  b(3) se(3) 
