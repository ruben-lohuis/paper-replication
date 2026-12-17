## ---------------------------------------------------------------------------
## EXTENSION: Table "Change in violation rates since start of experiment"
##
## Replication of Buntaine, Greenstone, He, Liu, Wang & Zhang (2024), "Does the
## Squeaky Wheel Get More Grease?", AER 114(3): 815-850 -- extension for
## Mini Conference 3 (floor effect).
##
## THE APPROACH (and where each step is in this script)
##  1. Split firms into bins by their number of violation-days before the
##     experiment (weeks 14-19): 0 | 1 | 2 | 3+                      (section 1)
##  2. Measure how much each bin's violation rate changed since the start of the
##     experiment                                                    (section 1-2)
##  3. Compare firms assigned to public appeals (T2) with the control firms OF THE
##     SAME BIN: Effect = change of Public - change of Control       (section 2)
##  4. Express that effect in absolute terms (probability points per day) and in
##     relative terms (as % of the control group's violation rate after the
##     start)                                                        (section 2-3)
##
## HYPOTHESIS: if it is only a floor effect (arithmetic), then
##   * the ABSOLUTE effect grows with the bin (more violations = more to cut), but
##   * the RELATIVE effect stays similar across bins.
## Read down the last two columns of the table.
##
## Table layout (Table 4 Panel C look: estimate, SE in parentheses below, title on
## top, notes at the bottom):
##   Bin | Change since start: Control, Public | Effect (Public - Control): Absolute, Relative
##
## CAUTIONS
##  * Control's change is regression to the mean (bins are defined from the
##    pre-period outcome); that is why the effect compares Public with Control of
##    the SAME bin.
##  * This is a plain before/after comparison of two groups (no fixed effects), so
##    it differs slightly from the regression version (extension_A_bins_regressions.R).
##    Firms are weighted equally here (the regression weights by days observed).
##  * Check the baseline rates in the table notes. If Public started above Control
##    within a bin, Public has more to regress, which flatters the effect. Since
##    treatment was randomised the gap is chance, but the 3+ bin is small.
##  * Relative effect SE: delta method, clustered by prefecture, ignoring the
##    (small) covariance between the effect and the control rate -> approximate.
##  * Relative effect is relative to the CONTROL group's average rate after the
##    start (what the treated firms would otherwise have had), as in
##    extension_A_bins_regressions.R.
##
## Stand-alone: loads only the 6 columns it needs, so it runs in seconds.
## Keep GROUP_BREAKS / GROUP_LABELS the same as in extension_event_study_groups.R.
##
## Output (result/): table_ext_change_violation_rates.html  (the table)
##                   table_ext_change_violation_rates.csv   (all numbers, one row per bin;
##                       includes the change relative to each group's OWN pre-rate, relown_*;
##                       write.csv2: semicolon + decimal comma)
## Usage: open "Replication Paper.Rproj", then source("code/extension_change_table.R")
## ---------------------------------------------------------------------------

if (!exists("data_files")) source("code/0_Setup.R")    # packages, paths, load_dta()
check_project_root()
library(modelsummary)

## 0. Settings -----------------------------------------------------------------
GROUP_BREAKS    <- c(-Inf, 0, 1, 2, Inf)              # (-Inf,0], (0,1], (1,2], (2,Inf)
GROUP_LABELS    <- c("0 days", "1 day", "2 days", "3+ days")
TABLE_ALL_FIRMS <- FALSE                              # TRUE adds an "All firms" row below the bins

## 1. Data and bins ------------------------------------------------------------
viol <- load_dta("violation_rr",
                 cols = c("count", "id", "post", "city_id1", "public", "firm_group")) %>%
  haven::zap_labels() %>%
  filter(!is.na(id), !is.na(count))     # one empty row + 71 rows without a violation value

# Violation days of each firm in the pre-experiment weeks (post == 0) -> bin
pre <- viol %>%
  filter(post == 0) %>%
  group_by(id) %>%
  summarise(pre_days = sum(count), .groups = "drop")

viol <- viol %>%
  left_join(pre, by = "id") %>%
  mutate(group = cut(pre_days, breaks = GROUP_BREAKS, labels = GROUP_LABELS))
stopifnot(!anyNA(viol$group))
rm(pre)

# One row per firm: average daily violation probability before (weeks 14-19) and after the start
firm_rates <- viol %>%
  group_by(id, group, city_id1, firm_group, public) %>%
  summarise(pre = mean(count[post == 0]), post = mean(count[post == 1]), .groups = "drop") %>%
  mutate(arm = case_when(firm_group == CONTROL_ARM ~ "Control", public == 1 ~ "Public"),
         d   = post - pre) %>%
  filter(!is.na(arm), is.finite(d))
rm(viol); invisible(gc())

## 2. Change per arm, and the effect (Public - Control), per bin ----------------------
# Average change in one group of firms, with prefecture-clustered SEs.
# rel = change relative to the group's OWN pre-experiment rate (delta method for a ratio of means).
change_stats <- function(d) {
  N  <- nrow(d)
  P  <- mean(d$pre)                      # average pre-experiment rate
  Dd <- mean(d$d)                        # average absolute change
  se_abs <- sqrt(sum(tapply(d$d - Dd, d$city_id1, sum)^2)) / N
  if (P > 0) {
    r      <- Dd / P
    psi    <- (d$d - r * d$pre) / P
    se_rel <- sqrt(sum(tapply(psi, d$city_id1, sum)^2)) / N
  } else {
    r <- NA_real_; se_rel <- NA_real_    # bin 0: pre-period rate is zero for everybody
  }
  tibble(n = N, pre = P, post = mean(d$post), abs = Dd, se_abs = se_abs,
         rel = 100 * r, se_rel = 100 * se_rel)
}

# Effect = (average change of Public firms) - (average change of Control firms), same bin.
# Regression d ~ public gives exactly this difference, with SEs clustered by prefecture.
# Relative effect = effect / control firms' average rate after the start (delta method).
effect_stats <- function(dg) {
  dg  <- dg %>% mutate(pub = as.numeric(arm == "Public"))
  m   <- feols(d ~ pub, data = dg, cluster = ~city_id1)
  eff <- unname(coef(m)["pub"]); se_eff <- unname(se(m)["pub"])
  cp     <- filter(dg, arm == "Control")
  m_post <- mean(cp$post)
  var_m  <- sum(tapply(cp$post - m_post, cp$city_id1, sum)^2) / nrow(cp)^2   # clustered variance of the control mean
  tibble(eff = eff, se_eff = se_eff, ctrl_post = m_post,
         rel_eff    = 100 * eff / m_post,
         se_rel_eff = 100 * sqrt(se_eff^2 / m_post^2 + eff^2 * var_m / m_post^4))
}

chg_groups <- c(GROUP_LABELS, if (TABLE_ALL_FIRMS) "All firms")
res <- bind_rows(lapply(chg_groups, function(g) {
  dg <- if (g == "All firms") firm_rates else filter(firm_rates, group == g)
  cc <- change_stats(filter(dg, arm == "Control"))
  pp <- change_stats(filter(dg, arm == "Public"))
  bind_cols(
    tibble(group = g, n_ctrl = cc$n, n_pub = pp$n,
           pre_ctrl = cc$pre, pre_pub = pp$pre, post_ctrl = cc$post, post_pub = pp$post,
           chg_ctrl = cc$abs, se_chg_ctrl = cc$se_abs, chg_pub = pp$abs, se_chg_pub = pp$se_abs,
           relown_ctrl = cc$rel, relown_pub = pp$rel),
    effect_stats(dg))
}))
write.csv2(res, paste0(result_path, "table_ext_change_violation_rates.csv"), row.names = FALSE)

## 3. Table in the Panel C style: two lines per bin (estimate / SE in parentheses) ----
fmt_n <- function(x, digits) formatC(x, format = "f", digits = digits)
se_n  <- function(x, digits) paste0("(", fmt_n(x, digits), ")")
chg_rows <- function(r) {
  data.frame(bin  = c(sub(" days?$", "", r$group), ""),            # "0 days" -> "0", "3+ days" -> "3+"
             ctrl = c(fmt_n(r$chg_ctrl, 3), se_n(r$se_chg_ctrl, 3)),
             pub  = c(fmt_n(r$chg_pub, 3),  se_n(r$se_chg_pub, 3)),
             eff  = c(fmt_n(r$eff, 3),      se_n(r$se_eff, 3)),
             rel  = c(paste0(fmt_n(r$rel_eff, 1), "%"), se_n(r$se_rel_eff, 1)))
}
chg_df <- bind_rows(lapply(seq_len(nrow(res)), function(i) chg_rows(res[i, ])))
names(chg_df) <- c("Bin (violation-days before RCT)", "Control", "Public", "Absolute", "Relative to control")

bins_txt <- sub(" days?$", "", res$group)
chg_notes <- c(
  paste("Change = average daily violation probability after the start of the experiment minus before it",
        "(weeks 14-19), computed per firm and averaged over the firms in the bin. Effect = change of Public firms",
        "minus change of Control firms in the same bin (a plain before/after comparison of two groups, no fixed",
        "effects). Relative = effect / the control firms' average violation rate after the start of the experiment."),
  paste("Bin = number of violation-days in weeks 14-19 (a violation-day: the daily average of any monitored",
        "pollutant exceeded its limit). Control = firms assigned to the control arm; Public = firms assigned to",
        "public appeals (T2), whether or not an appeal was actually filed."),
  paste("SEs in parentheses, clustered by prefecture (relative: delta method, approximate). Bins are defined by the",
        "pre-period outcome, so the Control change is regression to the mean; the effect nets it out."),
  paste0("Firms per bin (control / public): ",
         paste0(bins_txt, ": ", format(res$n_ctrl, big.mark = ",", trim = TRUE), " / ",
                format(res$n_pub, big.mark = ",", trim = TRUE), collapse = "; "), "."),
  paste0("Average violation rate before the start (control / public): ",
         paste0(bins_txt, ": ", fmt_n(res$pre_ctrl, 3), " / ", fmt_n(res$pre_pub, 3), collapse = "; "), ".")
)
chg_title <- "Table: Change in violation rates since start of experiment"
chg_path  <- paste0(result_path, "table_ext_change_violation_rates.html")

chg_tt <- tryCatch({
  tt_obj <- datasummary_df(chg_df, title = chg_title, notes = chg_notes, output = "tinytable")
  tt_obj <- tinytable::group_tt(tt_obj, j = list("Change since start of experiment" = 2:3,
                                                 "Effect of public appeals (Public - Control)" = 4:5))
  tinytable::save_tt(tt_obj, chg_path, overwrite = TRUE)
  tt_obj
}, error = function(e) {
  message("Spanning headers not available (", conditionMessage(e), ") -- saving a flat version instead.")
  flat <- chg_df
  names(flat) <- c("Bin (violation-days before RCT)", "Change: Control", "Change: Public",
                   "Effect: absolute", "Effect: relative to control")
  datasummary_df(flat, title = chg_title, notes = chg_notes, output = chg_path)
})

# Numbers in the console (unrounded versions are in the csv)
print(res %>% mutate(across(c(pre_ctrl, pre_pub, post_ctrl, post_pub, chg_ctrl, se_chg_ctrl, chg_pub, se_chg_pub,
                              eff, se_eff, ctrl_post), ~ round(.x, 4)),
                     across(c(relown_ctrl, relown_pub, rel_eff, se_rel_eff), ~ round(.x, 1))),
      n = Inf, width = Inf)
print(chg_tt)      # shows the table in the RStudio viewer
message("Saved ", chg_path, " and ", paste0(result_path, "table_ext_change_violation_rates.csv"))
