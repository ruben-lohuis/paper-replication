*-------------------------------------------------------------------------------
* Replication file for "The Squeaky Wheel Gets More Grease? Citizen Participation, Social Media, and Environmental Governance in China"
* Authors: Mark Buntaine, Michael Greenstone, Guojun He, Mengdi Liu, Shaoda Wang, Bing Zhang
* Date: 07/07/2023
*-------------------------------------------------------------------------------

clear all

*==============================================================================*
*                                                                              *
*                                   Setup                                      *
*                                                                              *
*==============================================================================*

cap ssc install coefplot
cap ssc install estout
cap ssc install ftools
cap ssc install hdfe
cap ssc install ivreg2
cap ssc install poi2hdfe
cap ssc install ranktest
cap ssc install reghdfe
cap ssc install schemepack

* For the installation of ftools, reghdfe, and ivreghdfe, please refer to http://scorreia.com/software/reghdfe/install.html for detailed information. Different versions of the packages might result in slight differences in the figures and the estimated standard errors.
cap net install ivreghdfe, from("https://raw.githubusercontent.com/sergiocorreia/ivreghdfe/master/src/") replace
