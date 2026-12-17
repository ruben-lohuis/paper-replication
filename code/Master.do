*-------------------------------------------------------------------------------
* Master file for "The Squeaky Wheel Gets More Grease? Citizen Participation, Social Media, and Environmental Governance in China"
* Authors: Mark Buntaine, Michael Greenstone, Guojun He, Mengdi Liu, Shaoda Wang, Bing Zhang
* Date: 07/07/2023
*-------------------------------------------------------------------------------

*** Instructions: Set path to directory with Codes, Data, and Results folders (including Results/figures folder).
***				  Then run master file to produce all output.

global path "Your path/Data_and_Code/"

cd "${path}"

do code/0_Setup.do
do code/1_Figures.do
do code/2_Tables.do



*** The End
