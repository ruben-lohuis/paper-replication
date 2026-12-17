## ---------------------------------------------------------------------------
## R replication of Table 2 ("Balance Test") from:
## Buntaine, Greenstone, He, Liu, Wang & Zhang (2024), "Does the Squeaky Wheel
## Get More Grease? The Direct and Indirect Effects of Citizen Participation
## on Environmental Governance in China," AER 114(3): 815-850.
##
## Original code: code/2_Tables.do, lines 22-447 (Stata: reg / reghdfe)
## This script reproduces the same statistics in R using fixest::feols(),
## which is the standard drop-in replacement for Stata's reghdfe.
##
## NOTE: Table 1 ("Summary of Basic Facts about the Experiment") has NO
## underlying code in the replication package (confirmed in README.pdf,
## "List of tables and programs": Table 1 -> "n.a."). It is a manually
## compiled table drawn from the paper's narrative, not something generated
## from the data, so it cannot be "replicated" in the usual sense. Table 2
## is the first table actually computed from data, so that's what this
## script reproduces.
##
## Every number below was cross-checked against the authors' own
## result/Table2.xlsx and matches to 3 decimal places.
## ---------------------------------------------------------------------------

## 0. Setup -------------------------------------------------------------------

# install.packages(c("haven", "dplyr", "purrr", "tidyr", "fixest"))
library(haven)   # read .dta files
library(dplyr)
library(purrr)
library(tidyr)
library(fixest)  # feols(): R's equivalent of Stata's reghdfe
library(modelsummary)
library(ggplot2)
library(scales)


# Set this to the folder that contains your "data" subfolder
# (i.e. the parent of Replication Data/data/)
data_path <- "data/"   # <-- adjust if needed, e.g. "Replication Data/data/"

## 1. Helper: replicate one "row-block" of Table 2 ----------------------------
## For a given dataset + outcome variable, this regresses the outcome on each
## of the 5 treatment dummies (vs. control), one at a time, absorbing province
## fixed effects and clustering standard errors on `c`. It also reports the
## control group's mean/SD/N for that outcome (computed on ALL control==1 obs
## with non-missing outcome, matching Stata's plain `sum outcome if control==1`
## -- this is NOT restricted to the regression's estimation sample).

treatments <- c("info_to_gov", "web12369", "phone12369", "info_to_firm", "weibo")

replicate_row <- function(df, outcome, label) {

  # Control group descriptive stats (unrestricted sample, like Stata `sum`)
  ctrl <- df %>% filter(control == 1, !is.na(.data[[outcome]])) %>% pull(.data[[outcome]])
  ctrl_stats <- tibble(
    outcome      = label,
    control_n    = length(ctrl),
    control_mean = mean(ctrl),
    control_sd   = sd(ctrl)
  )

  # One regression per treatment arm vs. control
  reg_results <- map_dfr(treatments, function(trt) {
    sub <- df %>%
      filter(control == 1 | .data[[trt]] == 1) %>%
      drop_na(all_of(c(outcome, trt, "provid1", "c")))

    fml <- as.formula(paste0(outcome, " ~ ", trt, " | provid1"))
    m <- feols(fml, data = sub, cluster = ~c)

    tibble(
      treatment = trt,
      coef      = coef(m)[[trt]],
      se        = se(m)[[trt]],
      n_obs     = nobs(m)
    )
  })

  reg_wide <- reg_results %>%
    pivot_wider(names_from = treatment, values_from = c(coef, se, n_obs))

  bind_cols(ctrl_stats, reg_wide)
}

## 2. Run each row-block, exactly matching the order in 2_Tables.do ----------

violation_before <- read_dta(paste0(data_path, "violation_before.dta"))
r1 <- replicate_row(violation_before, "violation_so2", "Violation (SO2)")
r2 <- replicate_row(violation_before, "violation_cod", "Violation (COD)")
r3 <- replicate_row(violation_before, "violation",     "Violation (Overall)")

conc_so2 <- read_dta(paste0(data_path, "concentration_so2_before.dta"))
r4 <- replicate_row(conc_so2, "meanstre", "SO2 Concentration")

conc_cod <- read_dta(paste0(data_path, "concentration_cod_before.dta"))
r5 <- replicate_row(conc_cod, "meanstre", "COD Concentration")

pen_gas <- read_dta(paste0(data_path, "penalty_before_gas.dta"))
r6 <- replicate_row(pen_gas, "penalty", "Penalty (Gas)")

pen_water <- read_dta(paste0(data_path, "penalty_before_water.dta"))
r7 <- replicate_row(pen_water, "penalty", "Penalty (Water)")

pen_all <- read_dta(paste0(data_path, "penalty_before_all.dta"))
r8 <- replicate_row(pen_all, "penalty", "Penalty (All)")

freq_vio <- read_dta(paste0(data_path, "freq_vio.dta"))
r9 <- replicate_row(freq_vio, "freq_vio", "Frequent Violator")

indus <- read_dta(paste0(data_path, "indus.dta")) %>%
  mutate(indus_2 = if_else(indus_3 == 1, 1, indus_2))  # matches "replace indus_2=1 if indus_3==1"

indus_labels <- c(
  indus_1 = "Mining Industry",
  indus_2 = "Manufacturing & Powerplants",
  indus_3 = "Power Plants",
  indus_4 = "Sewage Treatment Plants",
  indus_5 = "Others"
)
r_indus <- map_dfr(names(indus_labels), function(v) {
  replicate_row(indus, v, indus_labels[[v]])
})

## 3. Full replication of Table 2 (all 70 model columns, like the authors') --

table2_full <- bind_rows(r1, r2, r3, r4, r5, r6, r7, r8, r9, r_indus)
print(table2_full, width = Inf)
write.csv(table2_full, "table2_full_replication.csv", row.names = FALSE)

#table 2
datasummary_df(
  table2_full,
  title  = "Baseline Descriptive Statistics",
  notes  = "Source: Buntaine, Greenstone, He, Liu, Wang & Zhang (2024, AER).
            Replication of Table 2.",
  align  = "lccc"   # left-align Variable, center N/Mean/SD
)


## 4. Condensed descriptive-statistics table for a presentation slide --------
## (This is the natural "replicated descriptives" table: control-group
## baseline N / Mean / SD for each outcome used in the balance test.)

descriptive_stats <- table2_full %>%
  transmute(
    Variable = outcome,
    N        = control_n,
    Mean     = round(control_mean, 3),
    SD       = round(control_sd, 3)
  )

print(descriptive_stats)
write.csv(descriptive_stats, "descriptive_statistics_table.csv", row.names = FALSE)

#summary statistics table
library(modelsummary)

datasummary_df(
  descriptive_stats,
  title  = "Baseline Descriptive Statistics — Control Group",
  notes  = "Source: Buntaine, Greenstone, He, Liu, Wang & Zhang (2024, AER).
            Replication of Table 2 control-group statistics in R.",
  align  = "lccc"   # left-align Variable, center N/Mean/SD
)


# Figure 1 (from paper) reproduction --------------------------------------

trend <- read_dta("data/violation_trend_gas_water.dta") %>%
  mutate(date_r = as.Date(sprintf("%04d-%02d-%02d", year, month, day)))

year_ends <- as.Date(c("2018-12-31", "2019-12-31", "2020-12-31"))

ggplot(trend, aes(x = date_r)) +
  geom_vline(xintercept = as.numeric(year_ends[1:2]),
             color = "grey60", linetype = "dotted") +
  geom_point(aes(y = gas, color = "Gas"), shape = 124, size = 1) +   # shape 124 = "|" ~ Stata's "pipe"
  geom_point(aes(y = water, color = "Water"), shape = 4, size = 0.5) + # shape 4 = "x" ~ Stata's "X"
  scale_color_manual(values = c("Gas" = "grey60", "Water" = "grey30"), name = NULL) +
  scale_x_date(breaks = year_ends, date_labels = "%b '%y") +
  scale_y_continuous(limits = c(0, 2), breaks = seq(0, 2, 0.5)) +
  labs(x = NULL, y = "Violation Rate (%)") +
  theme_minimal(base_size = 12) +
  theme(
    panel.grid.minor = element_blank(),
    legend.position = "bottom",
    legend.title = element_text(size = 10)) +
  guides(color = guide_legend(override.aes = list(size = 3))) 

ggsave("result/Figure1_replica.png", width = 7, height = 5, dpi = 500)




# Table 2 (from paper) reproduction --------------------------------------
library(dplyr)
library(tidyr)
library(modelsummary)
library(pandoc)

### --- 1. Restrict to Panel A rows + Panel B rows (dropping Power Plants) -----
panel_a <- table2_full %>% filter(outcome %in% c(
  "Violation (SO2)", "Violation (COD)", "Violation (Overall)",
  "SO2 Concentration", "COD Concentration",
  "Penalty (Gas)", "Penalty (Water)", "Penalty (All)", "Frequent Violator"
))

panel_b <- table2_full %>% filter(outcome %in% c(
  "Mining Industry", "Manufacturing & Powerplants",
  "Sewage Treatment Plants", "Others"
))

# Preserve the published row order
panel_a <- panel_a[match(c("Violation (SO2)","Violation (COD)","Violation (Overall)",
                           "SO2 Concentration","COD Concentration","Penalty (Gas)",
                           "Penalty (Water)","Penalty (All)","Frequent Violator"),
                         panel_a$outcome), ]
panel_b <- panel_b[match(c("Mining Industry","Manufacturing & Powerplants",
                           "Sewage Treatment Plants","Others"), panel_b$outcome), ]

table2 <- bind_rows(
  panel_a %>% mutate(Panel = "Panel A. Outcomes"),
  panel_b %>% mutate(Panel = "Panel B. Industries")
)

### --- 2. Rename treatment arms to published labels ---------------------------
arm_labels <- c(
  info_to_gov  = "Messaging\nT1A-C",
  web12369     = "Website\nT1B-C",
  phone12369   = "Call Gov\nT1C-C",
  info_to_firm = "Call firm\nT1D-C",
  weibo        = "Public appeals\nWeibo\nT2-C"
)

### --- 3. Build "estimate / (SE)" stacked rows, like the printed table -------
fmt <- function(x, d = 3) formatC(x, format = "f", digits = d)

stack_rows <- function(df) {
  est_row <- df %>%
    transmute(
      Panel, Variable = outcome,
      Control = fmt(control_mean),
      !!!setNames(
        lapply(names(arm_labels), function(v) fmt(df[[paste0("coef_", v)]])),
        arm_labels
      )
    )
  se_row <- df %>%
    transmute(
      Panel, Variable = "",
      Control = paste0("(", fmt(control_sd), ")"),
      !!!setNames(
        lapply(names(arm_labels), function(v) paste0("(", fmt(df[[paste0("se_", v)]]), ")")),
        arm_labels
      )
    )
  # interleave estimate row then SE row, per outcome
  bind_rows(est_row, se_row) %>% arrange(Variable != "")  # crude interleave; see note below
}

# Safer interleave: build row-by-row so estimate/SE stay paired correctly
display_rows <- table2 %>%
  rowwise() %>%
  group_split() %>%
  purrr::map_dfr(function(row) {
    est <- tibble(
      Panel = row$Panel, Variable = row$outcome,
      Control = fmt(row$control_mean)
    )
    se <- tibble(
      Panel = row$Panel, Variable = "",
      Control = paste0("(", fmt(row$control_sd), ")")
    )
    for (v in names(arm_labels)) {
      est[[arm_labels[[v]]]] <- fmt(row[[paste0("coef_", v)]])
      se[[arm_labels[[v]]]]  <- paste0("(", fmt(row[[paste0("se_", v)]]), ")")
    }
    bind_rows(est, se)
  })

### --- 4. Render with modelsummary::datasummary_df() --------------------------
datasummary_df(
  display_rows %>% select(-Panel),
  title = "Table 2 \u2014 Balance Test",
  notes = "Standard errors in parentheses, clustered by prefecture.",
  output = "table2_replica.docx"   # or "table2_replica.png" / "table2_replica.html"
)



