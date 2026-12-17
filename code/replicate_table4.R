## ---------------------------------------------------------------------------
## R replication of Table 4 ("Heterogeneity Analyses on Firm Violations and
## Emission Concentrations") from:
## Buntaine, Greenstone, He, Liu, Wang & Zhang (2024), "Does the Squeaky Wheel
## Get More Grease?", AER 114(3): 815-850.
##
## Original code: code/2_Tables.do, lines 546-665 (Stata: reghdfe)
##
## Same preferred specification as Table 3, column (b) -- firm FE +
## day-by-province FE, SEs clustered two-way by prefecture and week -- but
## each model adds interactions with ONE firm characteristic X:
##   y = b1 T1xPost + b2 T2xPost + b3 (T1xPost)xX + b4 (T2xPost)xX + b5 PostxX + FE
##   Panel A: X = SOE       (majority shareholder is the government)
##   Panel B: X = Final     (`consumer`: firm produces a final good)
##   Panel C: X = Frequent  (`high_pre`: violated in the 7 weeks before the RCT)
## b1/b2 are the effects for firms with X = 0; b3/b4 are how much the effects
## differ for X = 1. Post x X lets X = 1 firms trend differently after the start.
##
## Unlike Table 3, the .do file does NOT blank out SO2/COD readings that equal
## their day x province x pollutant mean here, so neither does this script.
##
## VERIFICATION: the same 9 regressions were run on the full data. All 45
## coefficients and all 9 sample sizes match the published table; SEs match
## within ~0.3%, except Post x SOE in the SO2 column (6.164 vs. 6.286
## published, ~2%), the one model whose two-way clustered variance matrix
## needed the non-positive-definite fix -- Stata and fixest apply that fix in
## slightly different ways.
## ---------------------------------------------------------------------------

library(haven)
library(dplyr)
library(fixest)
library(modelsummary)

data_path <- "data/"
vars <- c("private_post", "public_post", "post", "soe", "consumer", "high_pre",
          "id", "day", "prov_id1", "city_id1", "week_pos")

## 1. Regression helper ----------------------------------------------------------
## Stata (for X = soe):
##   gen private_post_soe = private_post*soe
##   gen public_post_soe  = public_post*soe
##   gen post_soe         = post*soe
##   reghdfe y private_post public_post private_post_soe public_post_soe post_soe,
##           absorb(id i.day##i.prov_id1) vce(cluster city_id1 week_pos)
## The interactions get generic names (T1x, T2x, Px) so every model's
## coefficients can be pulled out the same way. Firms with X missing drop out
## automatically, which is why N differs across panels.

het_reg <- function(df, y, x) {
  df <- df %>% mutate(T1x = private_post * .data[[x]],
                      T2x = public_post  * .data[[x]],
                      Px  = post         * .data[[x]])
  fml <- as.formula(paste(y, "~ private_post + public_post + T1x + T2x + Px | id + day^prov_id1"))
  feols(fml, data = df, cluster = ~city_id1 + week_pos, fixef.rm = "singleton")
}

## 2. Run the 9 models (3 outcomes x 3 characteristics) --------------------------

hets <- c(A = "soe", B = "consumer", C = "high_pre")
models <- list(A = list(), B = list(), C = list())

violation_rr <- read_dta(paste0(data_path, "violation_rr.dta"),
                         col_select = all_of(c("count", vars)))
for (p in names(hets)) models[[p]]$Violation <- het_reg(violation_rr, "count", hets[[p]])
rm(violation_rr); gc()

so2_rr <- read_dta(paste0(data_path, "so2_rr.dta"), col_select = all_of(c("meanstre", vars)))
for (p in names(hets)) models[[p]]$SO2 <- het_reg(so2_rr, "meanstre", hets[[p]])
rm(so2_rr); gc()

cod_rr <- read_dta(paste0(data_path, "cod_rr.dta"), col_select = all_of(c("meanstre", vars)))
for (p in names(hets)) models[[p]]$COD <- het_reg(cod_rr, "meanstre", hets[[p]])
rm(cod_rr); gc()

## 3. Table-building helpers -------------------------------------------------------
## The paper reports violations to 3 decimals and SO2/COD to 1 decimal, with
## the SE in parentheses on the line below each coefficient.

out_cols <- c("Violation (1)", "SO2 (2)", "COD (3)")
digits   <- c(3, 1, 1)
fmt      <- function(x, d) formatC(x, format = "f", digits = d)

blank_row <- function(label) {
  df <- as.data.frame(matrix("", 1, 3, dimnames = list(NULL, out_cols)))
  cbind(term = label, df)
}

coef_rows <- function(ms, term, label) {
  est <- mapply(function(m, d) fmt(coef(m)[[term]], d), ms, digits)
  se  <- mapply(function(m, d) paste0("(", fmt(se(m)[[term]], d), ")"), ms, digits)
  df  <- as.data.frame(rbind(est, se))
  names(df) <- out_cols
  cbind(term = c(label, ""), df)
}

panel_block <- function(ms, title, x_label) {
  terms <- c(private_post = "Private appeals (T1 x Post)",
             public_post  = "Public appeals (T2 x Post)",
             T1x = paste0("Private appeals (T1 x Post) x ", x_label),
             T2x = paste0("Public appeals (T2 x Post) x ", x_label),
             Px  = paste0("Post x ", x_label))
  obs <- as.data.frame(t(format(sapply(ms, nobs), big.mark = ",")))
  names(obs) <- out_cols
  rbind(
    blank_row(title),
    do.call(rbind, lapply(names(terms), function(tm) coef_rows(ms, tm, terms[[tm]]))),
    cbind(term = "Observations", obs)
  )
}

fe_rows <- rbind(
  cbind(term = "Firm fixed effects",
        as.data.frame(matrix("Yes", 1, 3, dimnames = list(NULL, out_cols)))),
  cbind(term = "Province-by-day fixed effects",
        as.data.frame(matrix("Yes", 1, 3, dimnames = list(NULL, out_cols))))
)

table_notes <- paste(
  "Column 1 uses firm-day data (outcome: 1 if the firm violates an emission standard",
  "that day); columns 2-3 use pipe-day data (daily average SO2 in mg/m3, COD in mg/L).",
  "SOE = majority shareholder is the government; Final = firm produces a final good",
  "(by industry code); Frequent = firm committed violations in the seven weeks before",
  "the experiment. Firm and province-by-day fixed effects; SEs clustered two-way by",
  "prefecture and week, in parentheses."
)

## 4. Full Table 4, as in the paper ---------------------------------------------------

table4 <- rbind(
  panel_block(models$A, "Panel A. Ownership", "SOE"),
  panel_block(models$B, "Panel B. Product", "Final"),
  panel_block(models$C, "Panel C. Pretreatment violations", "Frequent"),
  fe_rows
)
names(table4)[1] <- " "

datasummary_df(
  table4,
  title  = "Table 4 - Heterogeneity Analyses on Firm Violations and Emission Concentrations (R replication)",
  notes  = table_notes,
  output = "result/table4_replica.html"
)

## 5. Panel C only (pretreatment violations) ------------------------------------------
## Panel C drives the paper's heterogeneity story: the treatment effects come
## almost entirely from firms that were already violating before the RCT
## (the T1/T2 x Frequent interactions), with little effect on other firms.

table4_panelC <- rbind(
  panel_block(models$C, "Pretreatment violations", "Frequent"),
  fe_rows
)
names(table4_panelC)[1] <- " "

datasummary_df(
  table4_panelC,
  title  = "Table 4, Panel C - Heterogeneity by Pretreatment Violations (R replication)",
  notes  = paste("Frequent = 1 if the firm committed pollution violations in the seven",
                 "weeks before the experiment. Firm and province-by-day fixed effects;",
                 "SEs clustered two-way by prefecture and week, in parentheses."),
  output = "result/table4_panelC_replica.html"
)
