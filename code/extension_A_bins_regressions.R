## ---------------------------------------------------------------------------
## EXTENSION A (steps 1, 2 and 4): Is the stronger response of frequent
## violators a "floor effect", or do they really respond more to appeals?
##
## Replication of Buntaine, Greenstone, He, Liu, Wang & Zhang (2024), "Does the
## Squeaky Wheel Get More Grease?", AER 114(3): 815-850 -- extension for
## Mini Conference 3. (Step 3, the event study by group, is in
## code/extension_event_study_groups.R, which uses the same four groups.)
##
## THE QUESTION
## Table 4 Panel C: appeals reduce violations much more for firms that violated
## before the experiment. Footnote 28 says this may be mechanical -- a firm that
## violates 20 days has 20 days to cut, a firm that never violates has none.
## The same percentage cut would then look 20 times bigger in "points".
##
## THE IDEA
## 1. Sort firms by their number of violation days in the six pre-experiment
##    weeks (14-19): 0 | 1 | 2 | 3+ days. (Violation day = the data's own
##    firm-day dummy `count`: 1 if the daily average of ANY monitored pollutant
##    exceeded its standard that day.)
## 2. Within each group, compare treated with control firms of the SAME group
##    (so mean reversion, which affects both, cancels out).
## 3. Report the effect in two ways:
##      points    the change in the daily probability of a violation
##      relative  100 * effect / (control group's post-period violation rate)
##                = "percent of what this group would otherwise have violated"
##    Floor effect  -> the points differ a lot between groups, the percentages
##                     are similar.
##    Real extra responsiveness -> the percentages are bigger for frequent violators.
##
## THE REGRESSION (the authors' Table 3, column (b), run separately per group)
##   count_it = b1 T1_i x Post_t + b2 T2_i x Post_t + firm FE + province-by-day FE + e_it
##   SEs clustered two-way by prefecture (city_id1) and week; 90% CIs.
## Three fixed-effect versions are run (FE_SPECS below):
##   authors         firm FE + province-by-day FE         (Table 3 col. b; the main one)
##   like_with_like  firm FE + province x intensity-type x day FE
##                   (step 4: T2 firms sit mostly in HIGH-intensity prefectures and
##                    control firms mostly in LOW ones; this compares firms only
##                    within the same province AND the same intensity type)
##   day_only        firm FE + day FE                      (Table 3 col. a)
## Each group is its own regression, which is the same as letting every group have
## its own time pattern -- needed because frequent violators fall by themselves.
##
## CAUTIONS
##  * Groups are small: 72-179 control firms in the 1/2/3+ groups. "No difference"
##    between groups is weak evidence of "the same". Read the confidence intervals.
##  * The relative CI uses the delta method, with the control rate's own sampling
##    error (clustered by prefecture) but WITHOUT the (small) covariance between the
##    effect and that rate. Treat the relative CIs as approximate.
##  * T1 (private appeals) has little effect on the main outcome; T2 is the one
##    to watch.
##  * Appeals only follow violations, so a firm with more violations gets more
##    appeals: "floor" and "dose" are tangled together.
##
## SANITY CHECK: the "All firms" rows with the "authors" FE should reproduce
## Table 3 column (1b): T1 about -0.002, T2 about -0.006.
##
## Output (result/):
##   ext_A_bins_regressions.csv           all estimates, long format (write.csv2:
##                                        semicolon + decimal comma)
##   Figure_ext_A_bins_<spec>.png / .pdf  points and percent effects by group
##
## Run time: 15 regressions on up to 7 million firm-days. Expect roughly 10-20
## minutes on a 16 GB M1 (not timed). The data are loaded once, with only the
## columns needed.
## Usage: open "Replication Paper.Rproj", then source("code/extension_A_bins_regressions.R")
## ---------------------------------------------------------------------------

if (!exists("data_files")) source("code/0_Setup.R")    # packages, paths, load_dta()
check_project_root()
library(ggplot2)

## 0. Settings -----------------------------------------------------------------
GROUP_BREAKS <- c(-Inf, 0, 1, 2, Inf)                  # (-Inf,0], (0,1], (1,2], (2,Inf)
GROUP_LABELS <- c("0 days", "1 day", "2 days", "3+ days")
CI_LEVEL     <- 0.90
FE_SPECS     <- c(authors        = "day^prov_id1",
                  like_with_like = "day^prov_id1^high",
                  day_only       = "day")
FE_MAIN      <- "authors"

## 1. Data and groups ----------------------------------------------------------
viol <- load_dta("violation_rr",
                 cols = c("count", "id", "day", "week_pos", "post", "city_id1", "prov_id1",
                          "firm_group", "private", "public", "private_post", "public_post",
                          "high")) %>%
  haven::zap_labels() %>%
  filter(!is.na(id), !is.na(count))     # one empty row + 71 rows without a violation value; the
                                        # regressions drop them anyway, but they would leave some
                                        # firms without a group

# Violation days of each firm in the pre-experiment weeks (post == 0)
pre <- viol %>%
  filter(post == 0) %>%
  group_by(id) %>%
  summarise(pre_days = sum(count), .groups = "drop")

viol <- viol %>%
  left_join(pre, by = "id") %>%
  mutate(group = cut(pre_days, breaks = GROUP_BREAKS, labels = GROUP_LABELS))
stopifnot(!anyNA(viol$group))
rm(pre)

groups <- c(GROUP_LABELS, "All firms")

## 2. One regression: group x fixed-effect version ---------------------------------
## Same call as in replicate_table3.R, only on the subsample of one group.
## (With two-way clustering the variance matrix can come out slightly
## non-positive-definite; fixest repairs this automatically -- you may see a
## message saying so. That is expected.)

run_group <- function(grp, spec) {
  d   <- if (grp == "All firms") viol else filter(viol, group == grp)
  fml <- as.formula(paste0("count ~ private_post + public_post | id + ", FE_SPECS[[spec]]))
  m   <- feols(fml, data = d, cluster = ~city_id1 + week_pos, fixef.rm = "singleton")

  arms <- c("T1 (private)" = "private_post", "T2 (public)" = "public_post")
  b    <- coef(m)[unname(arms)]
  s    <- se(m)[unname(arms)]
  pv   <- pvalue(m)[unname(arms)]
  ci   <- confint(m, level = CI_LEVEL)
  crit <- unname((ci[arms[[1]], 2] - ci[arms[[1]], 1]) / (2 * s[[1]]))   # same t critical value fixest uses

  # What the treated firms would have done without appeals: the control firms'
  # violation rate in the same group, before and after the start.
  ctrl   <- filter(d, firm_group == CONTROL_ARM)
  cp     <- filter(ctrl, post == 1)
  m_pre  <- mean(ctrl$count[ctrl$post == 0])
  m_post <- mean(cp$count)
  # sampling variance of the post-period control mean, clustered by prefecture
  var_m  <- sum(tapply(cp$count - m_post, cp$city_id1, sum)^2) / nrow(cp)^2

  rel    <- 100 * b / m_post
  se_rel <- 100 * sqrt(s^2 / m_post^2 + b^2 * var_m / m_post^4)   # delta method (see CAUTIONS)

  firms <- distinct(d, id, firm_group, private, public)
  tibble(group = grp, spec = spec, arm = names(arms),
         n_T1 = sum(firms$private == 1), n_T2 = sum(firms$public == 1),
         n_C  = sum(firms$firm_group == CONTROL_ARM),
         ctrl_pre = m_pre, ctrl_post = m_post,
         coef = unname(b), se = unname(s), p = unname(pv),
         lo = unname(b) - crit * unname(s), hi = unname(b) + crit * unname(s),
         rel = unname(rel), rel_lo = unname(rel) - crit * unname(se_rel),
         rel_hi = unname(rel) + crit * unname(se_rel),
         nobs = nobs(m))
}

## 3. Run everything --------------------------------------------------------------
message("Estimating ", length(FE_SPECS) * length(groups), " regressions ...")
res <- bind_rows(lapply(names(FE_SPECS), function(sp)
  bind_rows(lapply(groups, function(g) {
    message("  ", sp, " | ", g)
    run_group(g, sp)
  }))))
rm(viol); invisible(gc())

write.csv2(res, paste0(result_path, "ext_A_bins_regressions.csv"), row.names = FALSE)

## 4. Quick look in the console ------------------------------------------------------
main <- res %>%
  filter(spec == FE_MAIN) %>%
  transmute(group, arm, n_T1, n_T2, n_C,
            ctrl_pre = round(ctrl_pre, 4), ctrl_post = round(ctrl_post, 4),
            coef = round(coef, 4), se = round(se, 4), p = round(p, 3),
            rel_pct = round(rel, 0), rel_lo = round(rel_lo, 0), rel_hi = round(rel_hi, 0))
message("\nMain specification (authors' fixed effects). ctrl_pre/ctrl_post = control firms' daily ",
        "violation rate before/after the start.")
message("Sanity check: the 'All firms' rows should be close to Table 3 col. (1b): T1 -0.002, T2 -0.006.")
print(main, n = Inf, width = Inf)

## 5. Figures ----------------------------------------------------------------------------
long <- bind_rows(
  res %>% transmute(spec, group, arm, measure = "Effect on daily violation probability",
                    est = coef, lo = lo, hi = hi),
  res %>% transmute(spec, group, arm, measure = "Effect as % of the group's control rate",
                    est = rel, lo = rel_lo, hi = rel_hi)
) %>%
  filter(group != "All firms") %>%
  mutate(group = factor(group, levels = GROUP_LABELS))

fc <- res %>% filter(spec == FE_MAIN, arm == "T2 (public)", group != "All firms")
fmt <- function(x) format(x, big.mark = ",", trim = TRUE)
caption_txt <- paste0(
  "Firms per group (T1 / T2 / control): ",
  paste0(fc$group, ": ", fmt(fc$n_T1), " / ", fmt(fc$n_T2), " / ", fmt(fc$n_C), collapse = "; "),
  ". Groups = violation days in the pre-experiment weeks 14-19; each group is its own regression. ",
  "90% CIs, SEs clustered by prefecture and week. Percent = effect / control group's post-period ",
  "violation rate (approximate CIs).")
caption_txt <- paste(strwrap(caption_txt, width = 110), collapse = "\n")

SPEC_LABELS <- c(authors        = "Firm FE + province-by-day FE (authors' Table 3 col. b)",
                 like_with_like = "Firm FE + province x intensity-type x day FE (like with like)",
                 day_only       = "Firm FE + day FE (Table 3 col. a)")

plot_bins <- function(sp) {
  ggplot(filter(long, spec == sp), aes(x = group, y = est)) +
    geom_hline(yintercept = 0, linetype = "dashed") +
    geom_pointrange(aes(ymin = lo, ymax = hi), size = 0.4, color = "grey25") +
    facet_grid(measure ~ arm, scales = "free_y") +
    labs(x = "Violation days in the six weeks before the experiment", y = NULL,
         title = "Effect of appeals by past violation history",
         subtitle = SPEC_LABELS[[sp]], caption = caption_txt) +
    theme_minimal(base_size = 12) +
    theme(panel.grid.minor = element_blank(), strip.text = element_text(size = 11),
          plot.caption = element_text(size = 8, hjust = 0, color = "grey30"),
          plot.background = element_rect(fill = "white", color = NA))
}

for (sp in names(FE_SPECS)) {
  p <- plot_bins(sp)
  ggsave(paste0(result_path, "Figure_ext_A_bins_", sp, ".png"), p, width = 9, height = 6.5,
         dpi = 300, bg = "white")
  ggsave(paste0(result_path, "Figure_ext_A_bins_", sp, ".pdf"), p, width = 9, height = 6.5)
  if (sp == FE_MAIN) print(p)
}
message("Saved ", paste0(result_path, "ext_A_bins_regressions.csv"), " and 3 figures (png + pdf).")
