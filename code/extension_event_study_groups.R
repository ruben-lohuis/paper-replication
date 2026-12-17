## ---------------------------------------------------------------------------
## EXTENSION: Figure-3-style event studies by baseline-violation group
##
## Replication of Buntaine, Greenstone, He, Liu, Wang & Zhang (2024), "Does the
## Squeaky Wheel Get More Grease?", AER 114(3): 815-850 -- extension for
## Mini Conference 3.
##
## Figure 3 of the paper shows one event study per treatment arm for ALL firms.
## Here we repeat exactly that regression separately for groups of firms that
## differ in their violation history BEFORE the experiment, and draw the groups
## as separate lines in the same panel.
##
## Regression (one per group g and arm; arm = T1 "private" or T2 "public"):
##   count_it = sum_{k != 20} beta_k * (Arm_i x 1[week = k]) + firm FE + week FE + e_it
## estimated on the firms of group g that are in the arm or in the control.
## SEs clustered two-way by prefecture (city_id1) and week; 90% CIs.
##
## Groups (set GROUP_BREAKS / GROUP_LABELS below to change them):
##   number of violation days in the pre-experiment weeks (weeks 14-19)
##   0 days | 1 day | 2 days | 3+ days
##
## TWO WAYS TO NORMALISE THE LINES (both come from the SAME regressions)
##   ref20    beta_k is measured relative to week 20 (the RCT start week) -- this
##            is exactly Figure 3 of the paper.
##   premean  beta_k is measured relative to the AVERAGE of the six pre-weeks
##            (14-19): beta_k - mean(beta_14..beta_19). The standard errors come
##            from the full covariance matrix of the regression, so they are exact.
## Why both? A single reference week is noisy, and the noise is shared by every
## coefficient of the line. For all firms this hardly matters; for small groups
## with many violations (the "2 days" and "3+ days" groups have only ~70-90 control firms) the
## whole line can shift up or down. premean is the more robust choice for the
## small groups; ref20 reproduces the authors' figure. The "All firms" line is
## there as a sanity check: under ref20 it must look like the authors' Figure 3.
##
## TWO SCALES
##   absolute  the change in the daily probability of a violation
##   relative  100 * beta_k / (mean daily violation rate of the group's CONTROL
##             firms in the post period) -> "percent of what this group would
##             otherwise have violated". The denominator is treated as fixed,
##             so the relative CIs ignore its (small) sampling uncertainty.
##
## HOW TO READ THE LINES -- two cautions
##  1. The groups are defined from the pre-period OUTCOME. For the "0 days"
##     group the pre-period rate is zero for everybody by construction, so its
##     pre-period coefficients are flat and say nothing about pre-trends.
##     For the other groups, treated and control firms are selected in the same
##     way, so the pre-period coefficients are a valid balance check -- but
##     the groups are small (see the firm counts in the caption).
##  2. Mean reversion: high-violation firms improve even without treatment.
##     That is why every line is a TREATED-minus-CONTROL difference within the
##     same group, never a before/after change.
##
## Output (result/), for ref in {ref20, premean}:
##   Figure_ext_event_groups_absolute_<ref>.png / .pdf   lines per group, absolute
##   Figure_ext_event_groups_relative_<ref>.png / .pdf   lines per group, % of control
##   Figure_ext_event_groups_facets_<ref>.png / .pdf     one panel per group (absolute)
##   ext_event_study_groups.csv                          all coefficients, long format
##                                                       (write.csv2: semicolon + decimal comma)
##
## Run time: about as long as Figure 3 times the number of groups (the data are
## split by group, so memory is not an issue on 16 GB).
## Usage: open "Replication Paper.Rproj", then source("code/extension_event_study_groups.R")
## ---------------------------------------------------------------------------

if (!exists("data_files")) source("code/0_Setup.R")    # packages, paths, load_dta()
check_project_root()
library(ggplot2)

## 0. Settings -----------------------------------------------------------------
REF_WEEK     <- 20                                  # omitted week of the regression (RCT start)
PRE_WEEKS    <- 14:19                               # pre-experiment weeks
GROUP_BREAKS <- c(-Inf, 0, 1, 2, Inf)               # (-Inf,0], (0,1], (1,2], (2,Inf)
GROUP_LABELS <- c("0 days", "1 day", "2 days", "3+ days")
INCLUDE_ALL  <- TRUE          # also run "All firms" = the authors' Figure 3 (sanity check)
REL_YLIM     <- c(-200, 150)  # y-range of the relative figures (percent); lines are clipped, not dropped

## 1. Data and groups ----------------------------------------------------------
viol <- load_dta("violation_rr",
                 cols = c("count", "id", "week_pos", "post", "city_id1",
                          "private", "public", "firm_group")) %>%
  haven::zap_labels() %>%
  filter(!is.na(id), !is.na(count))   # a handful of rows (one empty row + 71 rows without a violation
                                      # value) would otherwise leave some firms without a group;
                                      # regressions drop these rows anyway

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

groups <- c(GROUP_LABELS, if (INCLUDE_ALL) "All firms")

# Number of firms per group and arm (goes into the figure caption)
firm_counts <- viol %>%
  distinct(id, group, firm_group, private, public) %>%
  group_by(group) %>%
  summarise(n_T1 = sum(private == 1), n_T2 = sum(public == 1),
            n_C = sum(firm_group == CONTROL_ARM), .groups = "drop") %>%
  mutate(group = as.character(group))
firm_counts <- bind_rows(firm_counts,
                         summarise(firm_counts, group = "All firms",
                                   n_T1 = sum(n_T1), n_T2 = sum(n_T2), n_C = sum(n_C)))

# Mean daily violation rate of the control firms of each group, pre and post
ctrl_means <- bind_rows(
  viol %>% filter(firm_group == CONTROL_ARM) %>% group_by(group = as.character(group), post) %>%
    summarise(m = mean(count), .groups = "drop"),
  viol %>% filter(firm_group == CONTROL_ARM) %>% group_by(post) %>%
    summarise(m = mean(count), .groups = "drop") %>% mutate(group = "All firms")
) %>%
  tidyr::pivot_wider(names_from = post, values_from = m, names_prefix = "post") %>%
  rename(ctrl_pre = post0, ctrl_post = post1)

## 2. Event study for one group and one arm -------------------------------------
## Same call as in replicate_figure3.R, only on the subsample of one group.
## (With two-way clustering the variance matrix can come out slightly
## non-positive-definite; fixest repairs this automatically -- you may see a
## message saying so. That is expected.)

# Re-express the coefficients relative to the mean of the pre-weeks.
#   b, V   coefficients and covariance matrix of the week dummies (week REF_WEEK omitted, so its b = 0)
#   new_k = b_k - mean_j(b_j), j in the pre-weeks;  variance = c' V c with c = e_k - w
recenter_on_pre <- function(b, V, weeks) {
  weeks_all <- sort(c(weeks, REF_WEEK))
  n   <- length(weeks_all)
  key <- as.character(weeks_all)
  b_full <- setNames(numeric(n), key)
  V_full <- matrix(0, n, n, dimnames = list(key, key))
  b_full[as.character(weeks)] <- b
  V_full[as.character(weeks), as.character(weeks)] <- V
  w <- as.numeric(weeks_all %in% PRE_WEEKS)
  w <- w / sum(w)
  C <- diag(n) - matrix(1, n, 1) %*% matrix(w, 1, n)       # row k = e_k - w
  tibble(week_pos = as.integer(weeks_all),
         coef = drop(C %*% b_full),
         se   = sqrt(pmax(diag(C %*% V_full %*% t(C)), 0)))
}

event_study_group <- function(grp, arm) {
  d <- viol %>% filter(.data[[arm]] == 1 | firm_group == CONTROL_ARM)
  if (grp != "All firms") d <- d %>% filter(group == grp)
  fml <- as.formula(paste0("count ~ i(week_pos, ", arm, ", ref = ", REF_WEEK, ") | id + week_pos"))
  m   <- feols(fml, data = d, cluster = ~city_id1 + week_pos, fixef.rm = "singleton")
  message(sprintf("  %-9s %-7s  %s firm-days", grp, arm, format(nobs(m), big.mark = ",")))

  b     <- coef(m)
  se_b  <- se(m)
  ci    <- confint(m, level = 0.90)
  crit  <- unname((ci[1, 2] - ci[1, 1]) / (2 * se_b[1]))   # same t critical value fixest uses
  weeks <- as.integer(sub("week_pos::(\\d+):.*", "\\1", names(b)))
  V     <- vcov(m)
  stopifnot(identical(rownames(V), names(b)))

  # (1) as in Figure 3: relative to week REF_WEEK
  ref20 <- tibble(week_pos = weeks, coef = unname(b), se = unname(se_b),
                  lo = ci[, 1], hi = ci[, 2]) %>%
    bind_rows(tibble(week_pos = as.integer(REF_WEEK), coef = 0, se = 0, lo = 0, hi = 0)) %>%
    mutate(ref = "ref20")
  # (2) relative to the mean of the pre-weeks
  premean <- recenter_on_pre(unname(b), V, weeks) %>%
    mutate(lo = coef - crit * se, hi = coef + crit * se, ref = "premean")

  bind_rows(ref20, premean) %>% arrange(ref, week_pos) %>% mutate(group = grp, arm = arm)
}

message("Estimating event studies ...")
est <- bind_rows(lapply(groups, function(g)
  bind_rows(event_study_group(g, "private"), event_study_group(g, "public"))))
rm(viol); invisible(gc())

## 3. Relative scale, export, plots ---------------------------------------------
## (this part only needs `est`, `ctrl_means` and `firm_counts`)

REF_LABELS <- c(ref20   = "Reference: RCT start week (week 20), as in Figure 3",
                premean = "Reference: average of the pre-experiment weeks (14-19)")

est <- est %>%
  left_join(ctrl_means, by = "group") %>%
  mutate(rel = 100 * coef / ctrl_post, rel_lo = 100 * lo / ctrl_post, rel_hi = 100 * hi / ctrl_post,
         group = factor(group, levels = groups),
         panel = factor(arm, levels = c("private", "public"),
                        labels = c("(a) T1: Private Appeal", "(b) T2: Public Appeal")),
         x = week_pos - 13)    # RCT start (week 20) at x = 7, as in Figure 3

write.csv2(est %>% select(ref, group, arm, week_pos, coef, se, lo, hi, rel, rel_lo, rel_hi,
                          ctrl_pre, ctrl_post),
           paste0(result_path, "ext_event_study_groups.csv"), row.names = FALSE)

# Caption: number of firms per group
fc <- firm_counts %>% filter(group %in% groups)
caption_for <- function(ref) {
  fmt <- function(x) format(x, big.mark = ",", trim = TRUE)
  txt <- paste0("Firms per group (T1 / T2 / control): ",
                paste0(fc$group, ": ", fmt(fc$n_T1), " / ", fmt(fc$n_T2), " / ", fmt(fc$n_C),
                       collapse = "; "),
                ". Groups = violation days in the pre-experiment weeks 14-19. ", REF_LABELS[[ref]],
                ". 90% CIs, SEs clustered by prefecture and week.")
  paste(strwrap(txt, width = 115), collapse = "\n")     # wrap so the caption fits the figure width
}

pal <- c("0 days" = "#0072B2", "1 day" = "#E69F00", "2 days" = "#009E73", "3+ days" = "#D55E00",
         "All firms" = "grey35")
pal <- pal[levels(est$group)]
if (anyNA(names(pal))) pal <- setNames(scales::hue_pal()(length(levels(est$group))), levels(est$group))

x_scale <- scale_x_continuous(breaks = c(7, 17, 27, 37),
                              labels = c("RCT Start", "Week 10", "Week 20", "Week 30"))
base_theme <- theme_minimal(base_size = 12) +
  theme(panel.grid.minor = element_blank(), axis.text.x = element_text(angle = 30, hjust = 1),
        strip.text = element_text(size = 12), legend.position = "bottom",
        plot.caption = element_text(size = 8, hjust = 0, color = "grey30"),
        plot.background = element_rect(fill = "white", color = NA))   # opaque, so PNGs also work on dark backgrounds

# Lines for each group, one panel per arm (like Figure 3). The "All firms" line is
# dotted and has no band; the other lines have a shaded 90% CI.
plot_overlay <- function(ref, y, ylo, yhi, ylab, ylim = NULL) {
  dd <- est %>% filter(ref == !!ref) %>%
    mutate(.y = .data[[y]], .lo = .data[[ylo]], .hi = .data[[yhi]])
  ggplot(dd, aes(x = x, color = group, fill = group)) +
    geom_hline(yintercept = 0, linetype = "dashed") +
    geom_vline(xintercept = 7, linetype = "dashed") +
    geom_ribbon(data = filter(dd, group != "All firms"), aes(ymin = .lo, ymax = .hi),
                alpha = 0.12, color = NA) +
    geom_line(aes(y = .y, linetype = (group == "All firms")), linewidth = 0.6) +
    geom_point(aes(y = .y), size = 1.1) +
    facet_wrap(~ panel) +
    x_scale + scale_color_manual(values = pal) + scale_fill_manual(values = pal) +
    scale_linetype_manual(values = c("FALSE" = "solid", "TRUE" = "dotted"), guide = "none") +
    coord_cartesian(ylim = ylim) +
    labs(x = NULL, y = ylab, color = "Violation days before the experiment",
         fill = "Violation days before the experiment", caption = caption_for(ref)) +
    base_theme
}

# One panel per group, Figure-3 look (CI as lines), free y-axis per group
plot_facets <- function(ref) {
  ggplot(filter(est, ref == !!ref), aes(x = x)) +
    geom_hline(yintercept = 0, linetype = "dashed") +
    geom_vline(xintercept = 7, linetype = "dashed") +
    geom_line(aes(y = lo), color = "steelblue", linewidth = 0.4) +
    geom_line(aes(y = hi), color = "steelblue", linewidth = 0.4) +
    geom_point(aes(y = coef), shape = 21, fill = "white", color = "grey40", size = 1.4) +
    facet_grid(group ~ panel, scales = "free_y") +
    x_scale +
    labs(x = NULL, y = "Probability of Violation (T - control)", caption = caption_for(ref)) +
    base_theme + theme(legend.position = "none")
}

save_fig <- function(p, name, w, h) {
  ggsave(paste0(result_path, name, ".png"), p, width = w, height = h, dpi = 300, bg = "white")
  ggsave(paste0(result_path, name, ".pdf"), p, width = w, height = h)
}

figs <- list()
for (r in c("ref20", "premean")) {
  figs[[paste0("abs_", r)]] <- plot_overlay(r, "coef", "lo", "hi", "Probability of Violation (T - control)")
  figs[[paste0("rel_", r)]] <- plot_overlay(r, "rel", "rel_lo", "rel_hi",
                                            "Effect as % of the group's control violation rate (post)", REL_YLIM)
  figs[[paste0("fac_", r)]] <- plot_facets(r)
  save_fig(figs[[paste0("abs_", r)]], paste0("Figure_ext_event_groups_absolute_", r), 10, 5.5)
  save_fig(figs[[paste0("rel_", r)]], paste0("Figure_ext_event_groups_relative_", r), 10, 5.5)
  save_fig(figs[[paste0("fac_", r)]], paste0("Figure_ext_event_groups_facets_", r), 9,
           2.4 * length(levels(est$group)) + 1)
}

print(figs$abs_premean); print(figs$rel_premean); print(figs$abs_ref20)
message("Saved 12 figure files and ", paste0(result_path, "ext_event_study_groups.csv"))
