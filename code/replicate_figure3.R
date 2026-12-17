## ---------------------------------------------------------------------------
## R replication of Figure 3 ("Event Studies") from:
## Buntaine, Greenstone, He, Liu, Wang & Zhang (2024), "Does the Squeaky Wheel
## Get More Grease?", AER 114(3): 815-850.
##
## Original code: code/1_Figures.do, lines 39-61 (Stata: reghdfe + coefplot)
##
## What the figure shows: week-by-week treatment effects on the daily
## probability of a violation, separately for
##   (a) T1 private appeals vs. control, and (b) T2 public appeals vs. control.
## Each panel comes from one regression:
##   count_it = sum_{k != 20} beta_k * (Treat_i x 1[week = k]) + firm FE + week FE + e_it
## Week 20 (the week the RCT started) is the omitted reference week, so every
## beta_k is measured relative to it. Weeks 14-19 are pre-treatment: estimates
## near zero there support the randomization ("no pre-trends").
## SEs clustered two-way by prefecture (city_id1) and week; 90% CIs.
##
## VERIFICATION: the same regressions were run on the full data and plotted;
## the result reproduces the authors' result/Figure3.pdf (same point
## estimates, same confidence bands).
## ---------------------------------------------------------------------------

library(haven)
library(dplyr)
library(fixest)
library(ggplot2)

data_path <- "data/"

# Load only the columns needed (violation_rr.dta is ~1GB / 34 columns)
viol <- read_dta(paste0(data_path, "violation_rr.dta"),
                 col_select = c(count, id, week_pos, city_id1,
                                private, public, firm_group))

## 1. Event-study regression for one treatment arm ----------------------------
## Stata:  keep if private==1 | firm_group==7
##         reghdfe count i.private##i.b(20).week_pos, absorb(id week_pos)
##                 vce(cluster city_id1 week_pos)
## In fixest, i(week_pos, private, ref = 20) creates exactly those
## private x week dummies, leaving out week 20. The main effects of `private`
## and `week_pos` are absorbed by the firm and week fixed effects anyway.
##
## Note: with two-way clustering the variance matrix can come out slightly
## non-positive-definite. Like Stata, fixest repairs this automatically
## (Cameron, Gelbach & Miller 2011 eigenvalue fix); you may see a message
## saying the VCOV "was fixed". That's expected.

event_study <- function(arm) {
  d <- viol %>% filter(.data[[arm]] == 1 | firm_group == 7)
  fml <- as.formula(paste0("count ~ i(week_pos, ", arm, ", ref = 20) | id + week_pos"))
  m <- feols(fml, data = d, cluster = ~city_id1 + week_pos, fixef.rm = "singleton")

  # 90% CIs. Like Stata's coefplot after reghdfe, fixest uses a t-distribution
  # with (number of clusters in the smallest dimension - 1) degrees of freedom.
  ci <- confint(m, level = 0.90)
  tibble(
    term = names(coef(m)),
    coef = unname(coef(m)),
    lo   = ci[, 1],
    hi   = ci[, 2]
  ) %>%
    mutate(week_pos = as.integer(sub("week_pos::(\\d+):.*", "\\1", term))) %>%
    select(-term) %>%
    bind_rows(tibble(week_pos = 20L, coef = 0, lo = 0, hi = 0)) %>%  # reference week
    arrange(week_pos) %>%
    mutate(arm = arm)
}

est <- bind_rows(event_study("private"), event_study("public"))
rm(viol); gc()

## 2. Plot ---------------------------------------------------------------------
## The data's first week is week 14, so x = week_pos - 13 puts the RCT start
## (week 20) at position 7 -- the same positions coefplot uses for its labels
## "RCT Start" (7), "Week 10" (17), "Week 20" (27), "Week 30" (37).

est <- est %>%
  mutate(x = week_pos - 13,
         panel = factor(arm, levels = c("private", "public"),
                        labels = c("(a) T1: Private Appeal", "(b) T2: Public Appeal")))

fig3 <- ggplot(est, aes(x = x)) +
  geom_hline(yintercept = 0, linetype = "dashed") +
  geom_vline(xintercept = 7, linetype = "dashed") +
  geom_line(aes(y = lo), color = "steelblue", linewidth = 0.4) +   # CI drawn as lines,
  geom_line(aes(y = hi), color = "steelblue", linewidth = 0.4) +   # like recast(rline)
  geom_point(aes(y = coef), shape = 21, fill = "white", color = "grey40", size = 1.6) +
  facet_wrap(~ panel) +
  scale_x_continuous(breaks = c(7, 17, 27, 37),
                     labels = c("RCT Start", "Week 10", "Week 20", "Week 30")) +
  scale_y_continuous(limits = c(-0.015, 0.005), breaks = seq(-0.015, 0.005, 0.005)) +
  labs(x = NULL, y = "Probability of Violation") +
  theme_minimal(base_size = 12) +
  theme(panel.grid.minor = element_blank(),
        axis.text.x = element_text(angle = 30, hjust = 1),
        strip.text = element_text(size = 12))

fig3
ggsave("result/Figure3_replica.png", fig3, width = 10, height = 4.5, dpi = 300)
