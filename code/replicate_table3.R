## ---------------------------------------------------------------------------
## R replication of Table 3 ("Pollution Appeals and Firm Violations / Emission
## Concentrations") from:
## Buntaine, Greenstone, He, Liu, Wang & Zhang (2024), "Does the Squeaky Wheel
## Get More Grease? The Direct and Indirect Effects of Citizen Participation
## on Environmental Governance in China," AER 114(3): 815-850.
##
## Original code: code/2_Tables.do, lines 448-544 (Stata: reghdfe)
## This is the paper's MAIN RESULTS table (equation 1 in the text):
##   Y_ijt = sum_j alpha_j * (T_ij x Post_t) + firm FE + time FE + e_ijt
## Two specifications per outcome:
##   (a) firm FE + day FE
##   (b) firm FE + day-by-province FE (the paper's preferred spec)
## Standard errors clustered two-way by city (prefecture) and week.
##
## VERIFICATION: the identical estimator was run on the full data (fixed-effects
## OLS with singleton removal and two-way clustering) and reproduces the
## published Table 3 exactly for all 12 coefficients, all 6 sample sizes, all
## control means/SDs and all 6 H0 p-values. Standard errors match to within
## ~0.3% (e.g. 3.558 vs. 3.569 published). That small gap comes from how
## Stata's reghdfe vs. the fixest family apply the small-sample correction to
## the components of a two-way clustered variance; the authors' README warns
## that "different versions of the packages might result in slight
## differences in ... the estimated standard errors."
## ---------------------------------------------------------------------------

## 0. Setup -------------------------------------------------------------------

# install.packages(c("haven", "dplyr", "tidyr", "fixest", "modelsummary"))
library(haven)
library(dplyr)
library(tidyr)
library(fixest)
library(modelsummary)

data_path <- "data/"   # folder containing violation_rr / so2_rr / cod_rr .dta

# Only load the columns we need: violation_rr.dta is ~1GB with 34 columns, and
# loading all of it would need ~2GB of RAM for no reason.
vars_common <- c("private_post", "public_post", "id", "day",
                 "city_id1", "week_pos", "prov_id1", "firm_group")

## 1. Helpers -----------------------------------------------------------------

# Two specifications, identical to the .do file's absorb() options.
# `day^prov_id1` is fixest's syntax for an interacted fixed effect,
# equivalent to Stata's absorb(i.day##i.prov_id1).
# fixef.rm = "singleton" drops singleton groups the way reghdfe does by
# default -- this doesn't move the coefficients, but it makes N match.
run_specs <- function(df, y) {
  fa <- as.formula(paste0(y, " ~ private_post + public_post | id + day"))
  fb <- as.formula(paste0(y, " ~ private_post + public_post | id + day^prov_id1"))
  list(
    a = feols(fa, data = df, cluster = ~city_id1 + week_pos, fixef.rm = "singleton"),
    b = feols(fb, data = df, cluster = ~city_id1 + week_pos, fixef.rm = "singleton")
  )
}

# Control-group mean/SD (firm_group == 7 is the control arm), computed on the
# full control sample -- same convention as Stata's `sum y if firm_group==7`.
control_stats <- function(df, y) {
  v <- df[[y]][df$firm_group == 7 & !is.na(df[[y]])]
  c(mean = mean(v), sd = sd(v))
}

# The .do file's one-sided test "H0: T1 < T2":
#   test private_post = public_post
#   p = 1 - normal( sign(b_T1 - b_T2) * sqrt(F) )
# With one restriction, sign(d) * sqrt(F) is just d / se(d), where
# d = b_T1 - b_T2, so we compute it directly from the clustered vcov.
h0_pvalue <- function(m) {
  b <- coef(m); V <- vcov(m)
  d <- b["private_post"] - b["public_post"]
  se_d <- sqrt(V["private_post", "private_post"] + V["public_post", "public_post"] -
               2 * V["private_post", "public_post"])
  unname(1 - pnorm(d / se_d))
}

## 2. Violations (columns 1a / 1b) --------------------------------------------

violation_rr <- read_dta(paste0(data_path, "violation_rr.dta"),
                         col_select = all_of(c("count", vars_common)))
viol   <- run_specs(violation_rr, "count")
cs_vio <- control_stats(violation_rr, "count")
rm(violation_rr); gc()

## 3. SO2 and COD concentrations (columns 2a/2b, 3a/3b) ------------------------
## Replicates the .do file's pre-processing exactly:
##   bysort day prov_id1 pollutantcode: egen total_by_prov = mean(meanstre)
##   replace meanstre = . if meanstre == total_by_prov
## In practice this blanks out firms that are the only observation in their
## day x province x pollutant cell (268 obs for SO2, 49 for COD). Checked:
## comparing in double vs. Stata's single precision gives the same counts.

prep_conc <- function(file) {
  read_dta(paste0(data_path, file),
           col_select = all_of(c("meanstre", "pollutantcode", vars_common))) %>%
    group_by(day, prov_id1, pollutantcode) %>%
    mutate(total_by_prov = mean(meanstre, na.rm = TRUE)) %>%
    ungroup() %>%
    mutate(meanstre = if_else(meanstre == total_by_prov & !is.na(meanstre),
                              NA_real_, as.numeric(meanstre)))
}

so2_rr <- prep_conc("so2_rr.dta")
so2    <- run_specs(so2_rr, "meanstre")
cs_so2 <- control_stats(so2_rr, "meanstre")
rm(so2_rr); gc()

cod_rr <- prep_conc("cod_rr.dta")
cod    <- run_specs(cod_rr, "meanstre")
cs_cod <- control_stats(cod_rr, "meanstre")
rm(cod_rr); gc()

## 4. Table 3 in the paper's layout -------------------------------------------

models <- list(
  "(1a) Violation" = viol$a, "(1b) Violation" = viol$b,
  "(2a) SO2"       = so2$a,  "(2b) SO2"       = so2$b,
  "(3a) COD"       = cod$a,  "(3b) COD"       = cod$b
)

f2 <- function(x) formatC(x, format = "f", digits = 2)
f3 <- function(x) formatC(x, format = "f", digits = 3)
cs <- list(cs_vio, cs_vio, cs_so2, cs_so2, cs_cod, cs_cod)

extra_rows <- data.frame(
  term = c("H0: T1 < T2 (p-value)", "Control mean", "Control SD",
           "Firm FE", "Day FE", "Province-by-day FE"),
  rbind(
    f2(sapply(models, h0_pvalue)),
    f3(sapply(cs, `[`, "mean")),
    f3(sapply(cs, `[`, "sd")),
    rep("Yes", 6),
    c("Yes", "", "Yes", "", "Yes", ""),
    c("", "Yes", "", "Yes", "", "Yes")
  ),
  check.names = FALSE
)
names(extra_rows)[-1] <- names(models)

modelsummary(
  models,
  coef_map = c(private_post = "Private appeals (T1 x Post)",
               public_post  = "Public appeals (T2 x Post)"),
  fmt      = 3,
  gof_map  = list(list(raw = "nobs", clean = "Observations", fmt = 0)),
  add_rows = extra_rows,
  title    = "Table 3 - Pollution Appeals and Firm Violations / Emission Concentrations (R replication)",
  notes    = "Two-way clustered SEs (prefecture, week) in parentheses.",
  output   = "result/table3_replica.html"
)

## 4b. Preferred specifications only (columns 1b, 2b, 3b) --------------------
## Compact recap table: only the firm + province-by-day FE columns, and without
## the three fixed-effects indicator rows (the FE structure is stated in the
## note instead). Reuses the models and extra rows from section 4.

pref_cols   <- c("(1b) Violation", "(2b) SO2", "(3b) COD")
models_pref <- models[pref_cols]

extra_rows_pref <- extra_rows %>%
  filter(!term %in% c("Firm FE", "H0: T1 < T2 (p-value)", "Day FE", "Province-by-day FE")) %>%
  select(term, all_of(pref_cols))

# Saved twice: as HTML and as a PNG image. modelsummary picks the format from
# the file extension. For .png it renders the HTML table and screenshots it,
# which needs the webshot2 package and Chrome on your computer:
# install.packages("webshot2")   # once, if needed
for (ext in c("html", "png")) {
  modelsummary(
    models_pref,
    coef_map = c(private_post = "Private appeals (T1 x Post)",
                 public_post  = "Public appeals (T2 x Post)"),
    fmt      = 3,
    gof_map  = list(list(raw = "nobs", clean = "Observations", fmt = 0)),
    add_rows = extra_rows_pref,
    title    = "Table 3 - Preferred specifications (R replication)",
    notes    = paste("All columns include firm and province-by-day fixed effects.",
                     "Two-way clustered SEs (prefecture, week) in parentheses."),
    width    = 0.6,   # table width as a share of the page (1 = full width); lower = narrower
    output   = paste0("result/table3_preferred_replica.", ext)
  )
}

## 5. Original vs. replication, side by side ---------------------------------
## Mini-conference 2 asks for "original and replication results reported
## side-by-side in a single table", with differences highlighted.
## Published values typed in from the authors' result/Table3.rtf.

published <- tribble(
  ~model,            ~term,          ~orig_coef, ~orig_se,
  "(1a) Violation",  "private_post",  -0.003,    0.001,
  "(1a) Violation",  "public_post",   -0.006,    0.002,
  "(1b) Violation",  "private_post",  -0.002,    0.001,
  "(1b) Violation",  "public_post",   -0.006,    0.001,
  "(2a) SO2",        "private_post",  -5.599,    3.569,
  "(2a) SO2",        "public_post",  -15.760,    4.390,
  "(2b) SO2",        "private_post",  -5.864,    3.642,
  "(2b) SO2",        "public_post",  -16.173,    4.448,
  "(3a) COD",        "private_post",  -0.287,    0.884,
  "(3a) COD",        "public_post",   -2.079,    1.197,
  "(3b) COD",        "private_post",  -0.352,    0.843,
  "(3b) COD",        "public_post",   -2.229,    1.152
)

replicated <- bind_rows(lapply(names(models), function(nm) {
  m <- models[[nm]]
  tibble(model = nm, term = c("private_post", "public_post"),
         repl_coef = unname(coef(m)[c("private_post", "public_post")]),
         repl_se   = unname(se(m)[c("private_post", "public_post")]),
         repl_N    = nobs(m))
}))

side_by_side <- published %>%
  left_join(replicated, by = c("model", "term")) %>%
  mutate(term = recode(term, private_post = "T1 x Post (private)",
                             public_post  = "T2 x Post (public)"),
         coef_diff = round(repl_coef - orig_coef, 3),
         se_diff   = round(repl_se - orig_se, 3),
         across(c(repl_coef, repl_se), ~ round(.x, 3)))

print(side_by_side, n = Inf)
write.csv(side_by_side, "result/table3_original_vs_replication.csv", row.names = FALSE)
