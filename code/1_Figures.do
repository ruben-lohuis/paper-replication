*-------------------------------------------------------------------------------
* Replication file for "The Squeaky Wheel Gets More Grease? Citizen Participation, Social Media, and Environmental Governance in China"
* Authors: Mark Buntaine, Michael Greenstone, Guojun He, Mengdi Liu, Shaoda Wang, Bing Zhang
* Date: 10/7/2023
*-------------------------------------------------------------------------------

clear all


*==============================================================================*
*                                                                              *
*                                   Figures                                    *
*                                                                              *
*==============================================================================*

*The most recent package versions are used as of September 2023.
*The estimates and output format may change slightly using different package versions.

set scheme s1color

*-------------------------------------------------------------------------------
*Figure 1. Violation Rates over Time
*-------------------------------------------------------------------------------
use data/violation_trend_gas_water.dta,clear
twoway (scatter gas date, mcolor(grey*0.8)  msymbol(pipe)  msize(tiny) )  ///
||(scatter water date, mcolor(grey*0.3)  msymbol(X)  msize(tiny)) , ///
ytitle("Violation Rate (%)") xtitle("") ///
legend(order(1 "Gas" 2 "Water")) ///
xlabel(21549 "18/12/31"  21914 "19/12/31" 22280 "20/12/31",angle(30)) ///
xline(21549  21914,lcolor(grey*0.6) lpattern(dot)) ylabel(0(0.5)2)
// graph export result/Figure1.pdf, as(pdf) replace

graph export result/Figure1.pdf,  replace

*-------------------------------------------------------------------------------
*Figure 2. Experimental Design
*-------------------------------------------------------------------------------

*-------------------------------------------------------------------------------
*Figure 3. Event Studies
*-------------------------------------------------------------------------------
use data/violation_rr,clear

preserve
keep if private==1| firm_group==7
eststo: quietly: reghdfe count i.private##i.b(20).week_pos,absorb(id week_pos) vce(cluster city_id1 week_pos)
coefplot, order (1.private#13.week_pos 1.private#14.week_pos 1.private#15.week_pos  1.private#16.week_pos  1.private#17.week_pos  1.private#18.week_pos  1.private#19.week_pos baselevel) baselevel  vertical drop( _cons 0.private 1.private 20.week_pos 1.private#20.week_pos ) yline(0, lp(dash)) ciopts(recast(rline) lcolor(emidblue*0.8) lwidth(*1)  ) lpattern(dash) lcolor(edkblue*0.8) mcolor(grey*0.5) msymbol(circle_hollow) msize(small)  level(90) xlab(7 "RCT Start" 17 "Week 10"  27 "Week 20" 37 "Week 30", labsize(medsmall) labcolor(black) axis(1) angle(30)) xline(7, lp(dash)) ylabel(-0.015(0.005)0.005) ytitle("Probability of Violation") title("(a) T1: Private Appeal")
graph save result/private,replace
restore

preserve
keep if public==1| firm_group==7
eststo: quietly: reghdfe count i.public##i.b(20).week_pos,absorb(id week_pos) vce(cluster city_id1 week_pos)
coefplot, order (1.public#13.week_pos 1.public#14.week_pos 1.public#15.week_pos  1.public#16.week_pos  1.public#17.week_pos  1.public#18.week_pos  1.public#19.week_pos baselevel) baselevel  vertical drop( _cons 0.public 1.public 20.week_pos 1.public#20.week_pos ) yline(0, lp(dash)) ciopts(recast(rline) lcolor(emidblue*0.8) lwidth(*1)  ) lpattern(dash) lcolor(edkblue*0.8) mcolor(grey*0.5) msymbol(circle_hollow) msize(small)  level(90) xlab(7 "RCT Start" 17 "Week 10"  27 "Week 20" 37 "Week 30" , labsize(medsmall) labcolor(black) axis(1) angle(30)) xline(7, lp(dash)) ylabel(-0.015(0.005)0.005) ytitle("Probability of Violation") title("(b) T2: Public Appeal")
graph save result/public,replace
restore


graph combine result/private.gph result/public.gph
graph save result/main, replace
graph export result/Figure3.pdf, replace

*-------------------------------------------------------------------------------
*Figure 4. Effects on Excessive Violations
*-------------------------------------------------------------------------------
use data/so2_rr,clear
append using data/cod_rr
replace so2_standard=. if so2_standard==99999 //99999 means missing values 
replace so2_standard=. if so2_standard==999999 //999999 means missing values 
replace cod_standard=. if cod_standard==99999 //99999 means missing values 
replace cod_standard=. if cod_standard==999999 //999999 means missing values 
gen emission_ratio=meanstre/so2_standard if pollutantcode==2
replace emission_ratio=meanstre/cod_standard if pollutantcode==11
gen deciles=.
replace deciles=1 if emission_ratio<0.4&emission_ratio!=.
replace deciles=2 if emission_ratio>=0.4&emission_ratio<0.8&emission_ratio!=.
replace deciles=3 if emission_ratio>=0.8&emission_ratio<1&emission_ratio!=.
replace deciles=4 if emission_ratio>=1&emission_ratio<2&emission_ratio!=.
replace deciles=5 if emission_ratio>=2&emission_ratio!=.

bys deciles: sum  emission_ratio if pollutantcode==2|pollutantcode==11
tab deciles,gen(dummy_)

preserve
est clear
reghdfe dummy_1 private_post public_post ,absorb(id i.prov_id1##i.day) vce(cluster city_id1 week_pos)
estimates store m1
reghdfe dummy_2 private_post public_post ,absorb(id i.prov_id1##i.day) vce(cluster city_id1 week_pos)
estimates store m2
reghdfe dummy_3 private_post public_post ,absorb(id i.prov_id1##i.day) vce(cluster city_id1 week_pos)
estimates store m3
reghdfe dummy_4 private_post public_post ,absorb(id i.prov_id1##i.day) vce(cluster city_id1 week_pos)
estimates store m4
reghdfe dummy_5 private_post public_post ,absorb(id i.prov_id1##i.day) vce(cluster city_id1 week_pos)
estimates store m5
restore

coefplot (m1 \ m2 \ m3\ m4\ m5  ), vertical drop(_cons private_post) ylabel(-0.02(0.01)0.02) yline(0, lp(dash))  ciopts(recast(rcap) lcolor(edkblue*0.9) lwidth(*0.8)) lpattern(-) lcolor(edkblue*0.9) mcolor(edkblue*0.8) msymbol(circle) msize(median) level(90) xline(3.5, lp(dash) ) aseq swapnames ///
   coeflabels(m1 = "0%-40%" ///
               m2 = "40%-80%"  ///
               m3 = "80%-100%" ///
			   m4 = "100%-200%" ///
			   m5 = ">200%"  ) ///  
xtitle("Emission / Limit") ytitle("Probability of being in Respective Bins")  text(0.014 2 "Compliance", box fcolor(white) lcolor(black)) text(0.014 4.5  "Violation", box fcolor(white) lcolor(black))  graphregion(col(white)) bgcol(orange*0.2) addplot(function y = 0.02 , range(3.5 5.5) recast(area) color(black%20) lwidth(none) base(0) yaxis(1) ylabel(,nogrid) || function y = -0.02 , range(3.5 5.5) recast(area) color(black%20) lwidth(none) base(0) yaxis(1) ylabel(,nogrid))
graph export result/Figure4.pdf, replace 



*-------------------------------------------------------------------------------
*Figure 5. Event Studies for High Intensity Region on Ambient Air Pollution Levels
*-------------------------------------------------------------------------------
use data/ambient_data.dta,clear
tostring time,gen(date)
gen day=date(date,"YMD")
gen week=week(day)

drop if week<12
eststo: quietly: reghdfe valueSO2_24h i.high##i.b(20).week,absorb(citycode i.week##i.prov_code) vce(cluster city week)
coefplot, order (1.high#13.week 1.high#14.week 1.high#15.week  1.high#16.week  1.high#17.week  1.high#18.week  1.high#19.week baselevel) baselevel  vertical drop( _cons 0.high 1.high 20.week 1.high#20.week ) yline(0, lp(dash)) ciopts(recast(rline) lcolor(emidblue*0.8) lwidth(*1)) lpattern(dash) lcolor(edkblue*0.8) mcolor(grey*0.5) msymbol(circle_hollow) msize(small)  level(90) xlab(8 "RCT Start" 18 "Week 10"  28 "Week 20" 38 "Week 30", labsize(medsmall) labcolor(black) axis(1) angle(30)) xline(8, lp(dash)) ylabel(-2(0.5)1) ytitle(Ambient SO2 Air Quality ({&mu}g/m3), margin(medsmall)) title("High Intensity Region")

graph export result/Figure5.pdf, replace

*-------------------------------------------------------------------------------
*Figure A1. Distribution of Weibo's Number of "Likes" and "Shares"
*-------------------------------------------------------------------------------
*---------------------------------
*NGO
*---------------------------------
use data/ngo_data.dta, clear
gen promotion=forward+comment+like
sum promotion
local m=`r(mean)' 
label variable promotion "Number of “likes” and “shares” (mean=2.8)"
hist promotion,bin(15) normopts(lcolor(grey*0.5)) xline(10) lcolor(emidblue) color(emidblue*0.7) title(Weibo appeals by an NGO) title("Weibo appeals by an NGO")
graph save result/ngo,replace 

*---------------------------------
*EPA
*---------------------------------
use data/city_averge_rate.dta, clear
sum promotion,d
drop if promotion>`r(p99)' // we drop the largest numbers to show distribution 
label variable promotion "Number of “likes” and “shares” (mean=3.5)"
hist promotion,bin(30) normopts(lcolor(grey*0.5)) xline(10) lcolor(emidblue) color(emidblue*0.7) title(Weibo postings from EPBs) title("Weibo postings from EPAs")
graph save result/epa,replace 
graph combine result/ngo.gph result/epa.gph

graph export result/FigureA1.pdf, replace

*-------------------------------------------------------------------------------
*Figure A2. Distribution of Pollution Emission Standards
*-------------------------------------------------------------------------------
set scheme white_tableau
use data/so2_rr,clear

replace so2_standard=. if so2_standard==999999 //999999 means missing values  
replace so2_standard=. if so2_standard==99999 //99999 means missing values  
duplicates drop id1,force
keep if so2_standard<=1000
sum so2_standard
local mean=`r(mean)'
local sd = `r(mean)'+`r(sd)'
local sdm=`r(mean)'-`r(sd)'
local sd2=`r(mean)'+2*`r(sd)'
local sd3=`r(mean)'+3*`r(sd)'
local sd4=`r(mean)'+4*`r(sd)'
histogram so2_standard, freq normal xaxis(1 2) ///
xlabel(`mean' "mean" `sd' "+ s.d." `sdm' "- s.d." `sd2' "+2 s.d." ///
`sd3' "+3 s.d." `sd4' "+4 s.d.", axis(2)) ///
xline(`mean') bin(22) /*ylabel(0(200)1200)*/ xtitle(SO2 standard)
graph save result/so2_standard,replace

use data/cod_rr,clear
replace cod_standard=. if cod_standard==999999 //999999 means missing values
replace cod_standard=. if cod_standard==99999 //99999 means missing values
duplicates drop id1,force
keep if cod_standard<=1000
sum cod_standard,d
local mean=`r(mean)'
local sd = `r(mean)'+`r(sd)'
local sdm=`r(mean)'-`r(sd)'
local sd2=`r(mean)'+2*`r(sd)'
local sd3=`r(mean)'+3*`r(sd)'
local sd4=`r(mean)'+4*`r(sd)'
histogram cod_standard, freq normal xaxis(1 2) ///
xlabel(`mean' "mean" `sd' "+ s.d." `sdm' "- s.d." `sd2' "+2 s.d." ///
`sd3' "+3 s.d." `sd4' "+4 s.d."  , axis(2)) ///
xline(`mean') bin(22) /*ylabel(0(400)2400)*/ xtitle(COD standard)
graph save result/cod_standard,replace

graph combine result/so2_standard.gph result/cod_standard.gph, ysize(2.5) xsize(4)
graph export result/FigureA2.pdf, replace

*-------------------------------------------------------------------------------
*Figure A3. Event Studies
*-------------------------------------------------------------------------------
set scheme s1color
use data/violation_rr,clear

*event: inform gov
preserve
keep if info_to_gov==1|firm_group==7
eststo: quietly: reghdfe count i.info_to_gov##i.b(20).week_pos,absorb(id week_pos) vce(cluster city_id1 week_pos)
coefplot,vertical drop(_cons) yline(0, lp(dash))	
coefplot, order (1.info_to_gov#13.week_pos 1.info_to_gov#14.week_pos 1.info_to_gov#15.week_pos  1.info_to_gov#16.week_pos  1.info_to_gov#17.week_pos  1.info_to_gov#18.week_pos  1.info_to_gov#19.week_pos baselevel) baselevel  vertical drop( _cons 0.info_to_gov 1.info_to_gov 20.week_pos 1.info_to_gov#20.week_pos ) yline(0, lp(dash)) ciopts(recast(rline) lcolor(emidblue*0.8) lwidth(*1)  ) lpattern(dash) lcolor(edkblue*0.8) mcolor(grey*0.5) msymbol(circle_hollow) msize(small)  level(90) xlab(7 "RCT Start" 17 "Week 10"  27 "Week 20" 37 "Week 30", labsize(medsmall) labcolor(black) axis(1) angle(30)) xline(7, lp(dash)) ylabel(-0.015(0.005)0.005) ytitle("Probability of Violation", margin(medium)) title("(a) T1A: Messaging Gov Privately",size(medium))
graph save result/infogov,replace
restore

*event: web12369
preserve
keep if web12369==1|firm_group==7
eststo: quietly: reghdfe count i.web12369##i.b(20).week_pos,absorb(id week_pos) vce(cluster city_id1 week_pos)
coefplot, order (1.web12369#13.week_pos 1.web12369#14.week_pos 1.web12369#15.week_pos  1.web12369#16.week_pos  1.web12369#17.week_pos  1.web12369#18.week_pos  1.web12369#19.week_pos baselevel) baselevel  vertical drop( _cons 0.web12369 1.web12369 20.week_pos 1.web12369#20.week_pos ) yline(0, lp(dash)) ciopts(recast(rline) lcolor(emidblue*0.8) lwidth(*1)  ) lpattern(dash) lcolor(edkblue*0.8) mcolor(grey*0.5) msymbol(circle_hollow) msize(small)   level(90) xlab(7 "RCT Start" 17 "Week 10"  27 "Week 20" 37 "Week 30" , labsize(medsmall) labcolor(black) axis(1) angle(30)) xline(7, lp(dash)) ylabel(-0.015(0.005)0.005) ytitle("Probability of Violation", margin(medium)) title("(b) T1B: Appeal Gov Website Privately",size(medium))
graph save result/web,replace
restore

*event: phone12369
preserve
keep if  phone12369==1|firm_group==7
eststo: quietly: reghdfe count i.phone12369##i.b(20).week_pos,absorb(id  week_pos) vce(cluster city_id1 week_pos)
coefplot, order (1.phone12369#13.week_pos 1.phone12369#14.week_pos 1.phone12369#15.week_pos  1.phone12369#16.week_pos  1.phone12369#17.week_pos  1.phone12369#18.week_pos  1.phone12369#19.week_pos baselevel) baselevel vertical drop(_cons 0.phone12369 1.phone12369 20.week_pos 1.phone12369#20.week_pos ) yline(0, lp(dash)) ciopts(recast(rline) lcolor(emidblue*0.8) lwidth(*1)  ) lpattern(dash) lcolor(edkblue*0.8) mcolor(grey*0.5) msymbol(circle_hollow) msize(small)  level(90) xlab(7 "RCT Start" 17 "Week 10"  27 "Week 20" 37 "Week 30", labsize(medsmall) labcolor(black) axis(1) angle(30)) xline(7, lp(dash)) ylabel(-0.015(0.005)0.005) ytitle("Probability of Violation", margin(medium)) title("(c) T1C: Call Gov Privately",size(medium))
graph save result/phone,replace
restore

*event: inform firm
preserve
keep if info_to_firm==1|firm_group==7
eststo: quietly:  reghdfe count i.info_to_firm##i.b(20).week_pos,absorb(id  week_pos) vce(cluster city_id1 week_pos)
coefplot, order (1.info_to_firm#13.week_pos 1.info_to_firm#14.week_pos 1.info_to_firm#15.week_pos  1.info_to_firm#16.week_pos  1.info_to_firm#17.week_pos  1.info_to_firm#18.week_pos  1.info_to_firm#19.week_pos baselevel) baselevel  vertical drop( _cons 0.info_to_firm 1.info_to_firm 20.week_pos 1.info_to_firm#20.week_pos ) yline(0, lp(dash)) ciopts(recast(rline) lcolor(emidblue*0.8) lwidth(*1)  ) lpattern(dash) lcolor(edkblue*0.8) mcolor(grey*0.5) msymbol(circle_hollow) msize(small)  level(90) xlab(7 "RCT Start" 17 "Week 10"  27 "Week 20" 37 "Week 30", labsize(medsmall) labcolor(black) axis(1) angle(30)) xline(7, lp(dash)) ylabel(-0.015(0.005)0.005) ytitle("Probability of Violation", margin(medium)) title("(d) T1D: Call Firm Privately",size(medium))
graph save result/infofirm,replace
restore

*event: weibo
preserve
keep if  weibo==1 | firm_group==7
eststo: quietly: reghdfe count i.weibo##i.b(20).week_pos,absorb(id  week_pos) vce(cluster city_id1 week_pos)
coefplot, order (1.weibo#13.week_pos 1.weibo#14.week_pos 1.weibo#15.week_pos  1.weibo#16.week_pos  1.weibo#17.week_pos  1.weibo#18.week_pos  1.weibo#19.week_pos baselevel) baselevel  vertical drop( _cons 0.weibo 1.weibo 20.week_pos 1.weibo#20.week_pos ) yline(0, lp(dash)) ciopts(recast(rline) lcolor(emidblue*0.8) lwidth(*1)  ) lpattern(dash) lcolor(edkblue*0.8) mcolor(grey*0.5) msymbol(circle_hollow) msize(small)  level(90)  xlab(7 "RCT Start" 17 "Week 10"  27 "Week 20" 37 "Week 30" , labsize(medsmall) labcolor(black) axis(1) angle(30)) xline(7, lp(dash)) ylabel(-0.015(0.005)0.005) ytitle("Probability of Violation", margin(medium)) title("(e) T2: Appeal Publicly on Weibo",size(medium))
graph save result/weibo,replace
restore


graph combine result/infogov.gph result/web.gph result/phone.gph result/infofirm.gph result/weibo.gph, ///
rows(3)  cols(2)   ysize(6) xsize(4.5)
graph save result/arms, replace
graph export result/FigureA3.pdf, replace

*-------------------------------------------------------------------------------
*Figure A4. Event Studies for Public and Private Appeals on Emission Concentrations
*-------------------------------------------------------------------------------
**event: SO2
use data/so2_rr
preserve
keep if private==1| firm_group==7
eststo: quietly: reghdfe meanstre i.private##i.b(10).biweek_pos,absorb(id biweek_pos) vce(cluster city_id1  biweek_pos)
coefplot, order (1.private#4.biweek_pos 1.private#5.biweek_pos 1.private#6.biweek_pos 1.private#7.biweek_pos 1.private#8.biweek_pos 1.private#9.biweek_pos  baselevel) baselevel  vertical drop( _cons 0.private 1.private 10.biweek_pos 1.private#10.biweek_pos ) yline(0, lp(dash))  ciopts(recast(rline) lcolor(emidblue*0.8) lwidth(*1)  ) lpattern(dash) lcolor(edkblue*0.8) mcolor(grey*0.5) msymbol(circle_hollow) msize(small) level(90)   xlab(3 "RCT Start" , labsize(medsmall) labcolor(black) axis(1)) xline(3, lp(dash)) ytitle("Emission Concentration of SO2 (mg/m3)", size(medsmall) margin(medium)) title("(a) T1: Private Appeal (SO2)",size(medsmall)) ylabel(-40(20)20)
graph save result/private_SO2,replace
restore

preserve
keep if public==1| firm_group==7
eststo: quietly: reghdfe meanstre i.public##i.b(10).biweek_pos,absorb(id biweek_pos)  vce(cluster city_id1 biweek_pos)
coefplot, order (1.public#4.biweek_pos 1.public#5.biweek_pos 1.public#6.biweek_pos 1.public#7.biweek_pos 1.public#8.biweek_pos 1.public#9.biweek_pos  baselevel) baselevel  vertical drop( _cons 0.public 1.public 10.biweek_pos 1.public#10.biweek_pos ) yline(0, lp(dash))  ciopts(recast(rline) lcolor(emidblue*0.8) lwidth(*1)  ) lpattern(dash) lcolor(edkblue*0.8) mcolor(grey*0.5) msymbol(circle_hollow) msize(small) level(90)   xlab(3 "RCT Start" , labsize(medsmall) labcolor(black) axis(1)) xline(3, lp(dash)) ytitle("Emission Concentration of SO2 (mg/m3)", size(medsmall) margin(medium)) title("(b) T2: Public Appeal (SO2)",size(medsmall)) ylabel(-40(10)20)
graph save result/public_SO2,replace
restore

*event: inform gov
preserve
keep if info_to_gov==1|firm_group==7
eststo: quietly: reghdfe meanstre i.info_to_gov##i.b(10).biweek_pos,absorb(id biweek_pos)  vce(cluster city_id1 biweek_pos)
coefplot, order (1.info_to_gov#4.biweek_pos 1.info_to_gov#5.biweek_pos 1.info_to_gov#6.biweek_pos 1.info_to_gov#7.biweek_pos 1.info_to_gov#8.biweek_pos 1.info_to_gov#9.biweek_pos  baselevel) baselevel  vertical drop( _cons 0.private 1.info_to_gov 10.biweek_pos 1.info_to_gov#10.biweek_pos ) yline(0, lp(dash))  ciopts(recast(rline) lcolor(emidblue*0.8) lwidth(*1)  ) lpattern(dash) lcolor(edkblue*0.8) mcolor(grey*0.5) msymbol(circle_hollow) msize(small) level(90)   xlab(3 "RCT Start" , labsize(medsmall) labcolor(black) axis(1)) xline(3, lp(dash)) title("(c) T1A: Messaging Gov Privately (SO2)",size(medsmall)) ylabel(-40(20)20)
graph save result/infogov_SO2,replace
restore

*event: web12369
preserve
keep if web12369==1|firm_group==7
eststo: quietly: reghdfe meanstre i.web12369##i.b(10).biweek_pos,absorb(id biweek_pos)  vce(cluster city_id1  biweek_pos)
coefplot, order (1.web12369#4.biweek_pos 1.web12369#5.biweek_pos 1.web12369#6.biweek_pos 1.web12369#7.biweek_pos 1.web12369#8.biweek_pos 1.web12369#9.biweek_pos  baselevel) baselevel  vertical drop( _cons 0.private 1.web12369 10.biweek_pos 1.web12369#10.biweek_pos ) yline(0, lp(dash))  ciopts(recast(rline) lcolor(emidblue*0.8) lwidth(*1)  ) lpattern(dash) lcolor(edkblue*0.8) mcolor(grey*0.5) msymbol(circle_hollow) msize(small) level(90)   xlab(3 "RCT Start" , labsize(medsmall) labcolor(black) axis(1)) xline(3, lp(dash)) title("(d) T1B: Appeal Gov Website Privately (SO2)",size(medsmall)) ylabel(-40(20)20)
graph save result/web12369_SO2,replace
restore

*event: phone12369
preserve
keep if  phone12369==1|firm_group==7
eststo: quietly: reghdfe meanstre i.phone12369##i.b(10).biweek_pos,absorb(id biweek_pos)  vce(cluster city_id1 biweek_pos)
coefplot, order (1.phone12369#4.biweek_pos 1.phone12369#5.biweek_pos 1.phone12369#6.biweek_pos 1.phone12369#7.biweek_pos 1.phone12369#8.biweek_pos 1.phone12369#9.biweek_pos  baselevel) baselevel  vertical drop( _cons 0.private 1.phone12369 10.biweek_pos 1.phone12369#10.biweek_pos ) yline(0, lp(dash))  ciopts(recast(rline) lcolor(emidblue*0.8) lwidth(*1)  ) lpattern(dash) lcolor(edkblue*0.8) mcolor(grey*0.5) msymbol(circle_hollow) msize(small) level(90)   xlab(3 "RCT Start" , labsize(medsmall) labcolor(black) axis(1)) xline(3, lp(dash)) title("(e) T1C: Call Gov Privately (SO2)",size(medsmall)) ylabel(-40(20)20)
graph save result/phone12369_SO2,replace
restore

*event: inform firm
preserve
keep if info_to_firm==1|firm_group==7
eststo: quietly: reghdfe meanstre i.info_to_firm##i.b(10).biweek_pos,absorb(id biweek_pos)  vce(cluster city_id1 biweek_pos)
coefplot, order (1.info_to_firm#4.biweek_pos 1.info_to_firm#5.biweek_pos 1.info_to_firm#6.biweek_pos 1.info_to_firm#7.biweek_pos 1.info_to_firm#8.biweek_pos 1.info_to_firm#9.biweek_pos  baselevel) baselevel  vertical drop( _cons 0.private 1.info_to_firm 10.biweek_pos 1.info_to_firm#10.biweek_pos ) yline(0, lp(dash))  ciopts(recast(rline) lcolor(emidblue*0.8) lwidth(*1)  ) lpattern(dash) lcolor(edkblue*0.8) mcolor(grey*0.5) msymbol(circle_hollow) msize(small) level(90)   xlab(3 "RCT Start" , labsize(medsmall) labcolor(black) axis(1)) xline(3, lp(dash)) title("(f) T1D: Call Firm Privately (SO2)",size(medsmall)) ylabel(-40(20)20)
graph save result/infofirm_SO2,replace
restore

*event: weibo
preserve
keep if  weibo==1 | firm_group==7
eststo: quietly: reghdfe meanstre i.weibo##i.b(10).biweek_pos,absorb(id biweek_pos)  vce(cluster city_id1 biweek_pos)
coefplot, order (1.weibo#4.biweek_pos 1.weibo#5.biweek_pos 1.weibo#6.biweek_pos 1.weibo#7.biweek_pos 1.weibo#8.biweek_pos 1.weibo#9.biweek_pos  baselevel) baselevel  vertical drop( _cons 0.private 1.weibo 10.biweek_pos 1.weibo#10.biweek_pos ) yline(0, lp(dash))  ciopts(recast(rline) lcolor(emidblue*0.8) lwidth(*1)  ) lpattern(dash) lcolor(edkblue*0.8) mcolor(grey*0.5) msymbol(circle_hollow) msize(small) level(90)   xlab(3 "RCT Start" , labsize(medsmall) labcolor(black) axis(1)) xline(3, lp(dash)) title("(g) T2: Appeal Publicly on Weibo (SO2)",size(medsmall)) ylabel(-40(20)20)
graph save result/weibo_SO2,replace
restore

**event: COD
use data/cod_rr,clear
preserve
keep if private==1| firm_group==7
eststo: quietly: reghdfe meanstre i.private##i.b(10).biweek_pos,absorb(id biweek_pos)  vce(cluster city_id1 biweek_pos)
coefplot, order (1.private#4.biweek_pos 1.private#5.biweek_pos 1.private#6.biweek_pos 1.private#7.biweek_pos 1.private#8.biweek_pos 1.private#9.biweek_pos  baselevel) baselevel  vertical drop( _cons 0.private 1.private 10.biweek_pos 1.private#10.biweek_pos ) yline(0, lp(dash)) ciopts(recast(rline) lcolor(emidblue*0.8) lwidth(*1)  ) lpattern(dash) lcolor(edkblue*0.8) mcolor(grey*0.5) msymbol(circle_hollow) msize(small)  level(90)   xlab(3 "RCT Start" , labsize(medsmall) labcolor(black) axis(1)) xline(3, lp(dash)) ytitle("Emission Concentration of COD (mg/L)", size(medsmall) margin(medium)) title("(h) T1: Private Appeal (COD)",size(medsmall)) ylabel(-6(2)4)
graph save result/private_COD,replace
restore

preserve
keep if pollutantcode==11
keep if public==1| firm_group==7
eststo: quietly: reghdfe meanstre i.public##i.b(10).biweek_pos,absorb(id biweek_pos)  vce(cluster city_id1 biweek_pos)
coefplot, order (1.public#4.biweek_pos 1.public#5.biweek_pos 1.public#6.biweek_pos 1.public#7.biweek_pos 1.public#8.biweek_pos 1.public#9.biweek_pos  baselevel) baselevel  vertical drop( _cons 0.public 1.public 10.biweek_pos 1.public#10.biweek_pos ) yline(0, lp(dash)) ciopts(recast(rline) lcolor(emidblue*0.8) lwidth(*1)  ) lpattern(dash) lcolor(edkblue*0.8) mcolor(grey*0.5) msymbol(circle_hollow) msize(small)  level(90)   xlab(3 "RCT Start" , labsize(medsmall) labcolor(black) axis(1)) xline(3, lp(dash)) ytitle("Emission Concentration of COD (mg/L)", size(medsmall) margin(medium)) title("(i) T2: Public Appeal (COD)",size(medsmall))  ylabel(-6(2)4)
graph save result/public_COD,replace
restore

*event: inform gov
preserve
keep if pollutantcode==11
keep if info_to_gov==1|firm_group==7
eststo: quietly: reghdfe meanstre i.info_to_gov##i.b(10).biweek_pos,absorb(id biweek_pos) vce(cluster city_id1  biweek_pos)
coefplot, order (1.info_to_gov#4.biweek_pos 1.info_to_gov#5.biweek_pos 1.info_to_gov#6.biweek_pos 1.info_to_gov#7.biweek_pos 1.info_to_gov#8.biweek_pos 1.info_to_gov#9.biweek_pos  baselevel) baselevel  vertical drop( _cons 0.private 1.info_to_gov 10.biweek_pos 1.info_to_gov#10.biweek_pos ) yline(0, lp(dash))  ciopts(recast(rline) lcolor(emidblue*0.8) lwidth(*1)  ) lpattern(dash) lcolor(edkblue*0.8) mcolor(grey*0.5) msymbol(circle_hollow) msize(small) level(90)   xlab(3 "RCT Start" , labsize(medsmall) labcolor(black) axis(1)) xline(3, lp(dash)) title("(g) T1A: Messaging Gov Privately (COD)",size(medsmall))  ylabel(-6(2)4)
graph save result/infogov_COD,replace
restore

*event: web12369
preserve
keep if pollutantcode==11
keep if web12369==1|firm_group==7
eststo: quietly: reghdfe meanstre i.web12369##i.b(10).biweek_pos,absorb(id biweek_pos)  vce(cluster city_id1 biweek_pos)
coefplot, order (1.web12369#4.biweek_pos 1.web12369#5.biweek_pos 1.web12369#6.biweek_pos 1.web12369#7.biweek_pos 1.web12369#8.biweek_pos 1.web12369#9.biweek_pos  baselevel) baselevel  vertical drop( _cons 0.private 1.web12369 10.biweek_pos 1.web12369#10.biweek_pos ) yline(0, lp(dash))  ciopts(recast(rline) lcolor(emidblue*0.8) lwidth(*1)  ) lpattern(dash) lcolor(edkblue*0.8) mcolor(grey*0.5) msymbol(circle_hollow) msize(small) level(90)   xlab(3 "RCT Start" , labsize(medsmall) labcolor(black) axis(1)) xline(3, lp(dash)) title("(d) T1B: Appeal Gov Website Privately (COD)",size(medsmall)) ylabel(-6(2)4)
graph save result/web12369_COD,replace
restore

*event: phone12369
preserve
keep if pollutantcode==11
keep if  phone12369==1|firm_group==7
eststo: quietly: reghdfe meanstre i.phone12369##i.b(10).biweek_pos,absorb(id biweek_pos)  vce(cluster city_id1 biweek_pos)
coefplot, order (1.phone12369#4.biweek_pos 1.phone12369#5.biweek_pos 1.phone12369#6.biweek_pos 1.phone12369#7.biweek_pos 1.phone12369#8.biweek_pos 1.phone12369#9.biweek_pos  baselevel) baselevel  vertical drop( _cons 0.private 1.phone12369 10.biweek_pos 1.phone12369#10.biweek_pos ) yline(0, lp(dash))  ciopts(recast(rline) lcolor(emidblue*0.8) lwidth(*1)  ) lpattern(dash) lcolor(edkblue*0.8) mcolor(grey*0.5) msymbol(circle_hollow) msize(small) level(90)   xlab(3 "RCT Start" , labsize(medsmall) labcolor(black) axis(1)) xline(3, lp(dash)) title("(k) T1C: Call Gov Privately (COD)",size(medsmall)) ylabel(-6(2)4)
graph save result/phone12369_COD,replace
restore

*event: inform firm
preserve
keep if pollutantcode==11
keep if info_to_firm==1|firm_group==7
eststo: quietly: reghdfe meanstre i.info_to_firm##i.b(10).biweek_pos,absorb(id biweek_pos) vce(cluster city_id1  biweek_pos)
coefplot, order (1.info_to_firm#4.biweek_pos 1.info_to_firm#5.biweek_pos 1.info_to_firm#6.biweek_pos 1.info_to_firm#7.biweek_pos 1.info_to_firm#8.biweek_pos 1.info_to_firm#9.biweek_pos  baselevel) baselevel  vertical drop( _cons 0.private 1.info_to_firm 10.biweek_pos 1.info_to_firm#10.biweek_pos ) yline(0, lp(dash))  ciopts(recast(rline) lcolor(emidblue*0.8) lwidth(*1)  ) lpattern(dash) lcolor(edkblue*0.8) mcolor(grey*0.5) msymbol(circle_hollow) msize(small) level(90)   xlab(3 "RCT Start" , labsize(medsmall) labcolor(black) axis(1)) xline(3, lp(dash)) title("(l) T1D: Call Firm Privately (COD)",size(medsmall)) ylabel(-6(2)4)
graph save result/infofirm_COD,replace
restore

*event: weibo
preserve
keep if pollutantcode==11
keep if  weibo==1 | firm_group==7
eststo: quietly: reghdfe meanstre i.weibo##i.b(10).biweek_pos,absorb(id biweek_pos)  vce(cluster city_id1  biweek_pos)
coefplot, order (1.weibo#4.biweek_pos 1.weibo#5.biweek_pos 1.weibo#6.biweek_pos 1.weibo#7.biweek_pos 1.weibo#8.biweek_pos 1.weibo#9.biweek_pos  baselevel) baselevel  vertical drop( _cons 0.private 1.weibo 10.biweek_pos 1.weibo#10.biweek_pos ) yline(0, lp(dash))  ciopts(recast(rline) lcolor(emidblue*0.8) lwidth(*1)  ) lpattern(dash) lcolor(edkblue*0.8) mcolor(grey*0.5) msymbol(circle_hollow) msize(small) level(90)   xlab(3 "RCT Start" , labsize(medsmall) labcolor(black) axis(1)) xline(3, lp(dash)) title("(m) T2: Appeal Publicly on Weibo (COD)",size(medsmall)) ylabel(-6(2)4)
graph save result/weibo_COD,replace
restore

graph combine result/private_SO2.gph result/public_SO2.gph , rows(1)  cols(2)  
graph save result/SO2_aggregate,replace
graph combine result/infogov_SO2.gph result/web12369_SO2.gph result/phone12369_SO2.gph ///
result/infofirm_SO2.gph result/weibo_SO2.gph, rows(2)  cols(3)  
graph save result/SO2,replace
graph combine result/private_COD.gph result/public_COD.gph, rows(1)  cols(2) 
graph save result/COD_aggregate,replace
graph combine result/infogov_COD.gph result/web12369_COD.gph result/phone12369_COD.gph ///
result/infofirm_COD.gph result/weibo_COD.gph, rows(2)  cols(3)  
graph save result/COD,replace
graph combine  result/SO2_aggregate.gph result/SO2.gph result/COD_aggregate.gph result/COD.gph,rows(2)  cols(2)   ysize(2) xsize(5)
graph export result/FigureA4.pdf, replace

