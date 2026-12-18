# Replication and extension of Buntaine et al. (2024)

Code for our final paper in **GRAD-E1460 Empirical Environmental Economics** (Hertie School, Fall 2026), by Sakshi Singh Jakhar and Ruben Lohuis.

We replicate and extend:

> Buntaine, M. T., M. Greenstone, G. He, M. Liu, S. Wang and B. Zhang (2024). "Does the Squeaky Wheel Get More Grease? The Direct and Indirect Effects of Citizen Participation on Environmental Governance in China." *American Economic Review* 114(3): 815–850.

The authors' code is written in Stata. We translated the parts we needed to R, using the `fixest` package instead of Stata's `reghdfe`.

## Data

The data are **not included** in this repository (3.8 GB, and they belong to the authors). Download the authors' replication package from openICPSR:

https://doi.org/10.3886/E194521V1

and copy the `.dta` files from its `data` folder into the `data/` folder of this project. `code/0_Setup.R` checks that all files are there.

## Requirements

- R and RStudio
- R packages: `haven`, `dplyr`, `tidyr`, `purrr`, `fixest`, `modelsummary`, `ggplot2` (installed automatically by `code/0_Setup.R` if missing; `tinytable` and `flextable` are optional)
- At least 16 GB of RAM: `violation_rr.dta` alone is about 1 GB. The scripts only load the columns they need.

## How to run

1. Open `Replication Paper.Rproj` in RStudio. This sets the working directory to the project folder.
2. **Replication:** run `source("code/Master.R")`. This runs the five replication scripts below and writes a run log and session info to `result/`.
3. **Extension 1 (floor effect):** run the four `extension_*.R` scripts. `extension_event_study_groups.R` must run before `extension_event_study_public_relative.R`, which uses its output.

## Which script produces what

| Paper | Script | Output (in `result/` unless stated) |
|---|---|---|
| Figure 1 of the original paper, Table 2 (balance test), descriptives | `replicate_table2.R` | `Figure1_replica.png`, `table2_replica.html`; `table2_full_replication.csv` and `descriptive_statistics_table.csv` in the project folder |
| Table 3 (main results) and Table A1 (original vs. replication) | `replicate_table3.R` | `table3_replica.html`, `table3_preferred_replica.html`, `table3_original_vs_replication.csv` |
| Table 4 (heterogeneity) | `replicate_table4.R` | `table4_replica.html`, `table4_panelC_replica.html` |
| Figure 3 of the original paper (event studies) | `replicate_figure3.R` | `Figure3_replica.png` |
| Figure 4 of the original paper (excessive violations) | `replicate_figure4.R` | `Figure4_replica.png` |
| Extension 1, Table 1 (effect by bin of earlier violation days) | `extension_change_table.R` | `table_ext_change_violation_rates.html` / `.csv` |
| Extension 1, regression version by bin | `extension_A_bins_regressions.R` | `ext_A_bins_regressions.csv`, `Figure_ext_A_bins_*.png` |
| Extension 1, Figure A2 (relative effect over time) | `extension_event_study_groups.R`, then `extension_event_study_public_relative.R` | `ext_event_study_groups.csv`, `Figure_ext_event_public_relative_facets.png` |

## Other files

- `0_Setup.do`, `Master.do`, `1_Figures.do`, `2_Tables.do`: the authors' original Stata code, unchanged.
- `0_Setup.R`: installs and loads packages, sets the paths and checks the data.
- `1_Load_Data.R`: helper to explore the datasets (no regressions).

## Use of AI

The R scripts were written with the help of Claude (Anthropic), based on the authors' Stata code. All replicated results were checked against the published tables (see Table A1 of the paper).
