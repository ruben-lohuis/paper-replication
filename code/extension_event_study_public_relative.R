## ---------------------------------------------------------------------------
## EXTENSION: Development of the public-appeal effect over the weeks, by bin
##
## Replication of Buntaine, Greenstone, He, Liu, Wang & Zhang (2024), "Does the
## Squeaky Wheel Get More Grease?", AER 114(3): 815-850 -- extension for
## Mini Conference 3 (floor effect).
##
## What the figure shows
##   * only public appeals (T2) vs. control firms of the SAME bin of past violation-days
##   * only the RELATIVE effect: the weekly effect as % of the bin's control firms'
##     average violation rate after the start of the experiment
##   * dots = the individual weekly estimates (weeks before the start included)
##   * line + band = loess smoother (geom_smooth) of the weekly estimates since the
##     start of the experiment, one per bin
## If it is only a floor effect, the bins' lines should lie in the same range, even
## though the absolute effects differ a lot.
##
## Needs result/ext_event_study_groups.csv, which is written by
## code/extension_event_study_groups.R -- run that script first. This script does
## no estimation, so it runs in seconds.
##
## HOW TO READ IT
##  * Weeks are measured in weeks since the start of the experiment (0 = start week).
##    The weekly effects are expressed relative to the average of the six pre-weeks
##    (the "premean" reference of the event-study script), so the weeks before the
##    start scatter around zero by construction. For the 0-day bin they are exactly
##    zero (nobody violated before the start).
##  * The smoother is fitted to the weekly dots since the start only. Its band shows
##    how well a smooth curve fits the weekly scatter; it is NOT the sampling
##    uncertainty of each weekly estimate (those intervals are in the event-study
##    figures Figure_ext_event_groups_*). Small bins have noisy dots and wide bands.
##
## Output (result/):
##   Figure_ext_event_public_relative_overlay.png / .pdf   all bins in one panel
##   Figure_ext_event_public_relative_facets.png / .pdf    one panel per bin (easier to read)
## Usage: open "Replication Paper.Rproj", then
##        source("code/extension_event_study_public_relative.R")
## ---------------------------------------------------------------------------

if (!exists("data_files")) source("code/0_Setup.R")    # packages, paths
check_project_root()
library(ggplot2)

## 0. Settings -----------------------------------------------------------------
REF            <- "premean"     # "premean" (robust for small bins) or "ref20" (as in the authors' Figure 3)
GROUP_LABELS   <- c("0 days", "1 day", "2 days", "3+ days")
SHOW_ALL_FIRMS <- FALSE         # TRUE adds the "All firms" line as a sanity check
SMOOTH_SPAN    <- 0.75          # loess span: smaller = wigglier line
SMOOTH_LEVEL   <- 0.90          # confidence level of the band (90% as in the other figures)
YLIM           <- c(-180, 80)   # y-range in percent; all weekly dots fit inside

## 1. Data ----------------------------------------------------------------------
# write.csv2 format: semicolon-separated, decimal comma
est <- read.csv2(paste0(result_path, "ext_event_study_groups.csv")) %>%
  as_tibble() %>%
  filter(ref == REF, arm == "public",
         group %in% c(GROUP_LABELS, if (SHOW_ALL_FIRMS) "All firms")) %>%
  mutate(group = droplevels(factor(group, levels = c(GROUP_LABELS, "All firms"))),
         x = week_pos - 20)                     # weeks since the start (0 = start week)
stopifnot(nrow(est) > 0)

## 2. Plot ------------------------------------------------------------------------
caption_txt <- paste(strwrap(paste0(
  "Public appeals (T2) vs. control firms of the same bin; each bin is estimated separately. ",
  "Effect in % of the bin's control violation rate after the start of the experiment. ",
  "Bins = violation-days in the six weeks before the start. Dots: weekly estimates; ",
  "line and band: loess smoother (", round(100 * SMOOTH_LEVEL), "% band) over the weeks since the start. ",
  "Reference for the weekly effects: average of the pre-experiment weeks."), width = 110), collapse = "\n")

make_plot <- function(facet = FALSE) {
  p <- ggplot(est, aes(x = x, y = rel, colour = group, fill = group)) +
    geom_hline(yintercept = 0, linetype = "dashed") +
    geom_vline(xintercept = -0.5, linetype = "dashed") +              # start of the experiment
    geom_point(alpha = 0.5, size = 1) +
    geom_smooth(data = filter(est, x >= 0), method = "loess", formula = y ~ x,
                span = SMOOTH_SPAN, level = SMOOTH_LEVEL, se = TRUE, alpha = 0.2, size = 1) +
    scale_x_continuous(breaks = seq(-5, 35, by = 5)) +
    scale_y_continuous(labels = function(v) paste0(v, "%")) +
    coord_cartesian(ylim = YLIM) +
    labs(x = "Weeks since the start of the experiment",
         y = "% of the bin's control violation rate",   # vertical y-axis description
         title = "Effect of public appeals, relative to control group",   # title on top
         colour = "Violation-days before the experiment",
         fill   = "Violation-days before the experiment",
         caption = caption_txt) +
    theme_minimal(base_size = 12) +
    theme(legend.position = "bottom", panel.grid.minor = element_blank(),
          plot.title.position = "plot",                  # align the title with the left edge of the plot
          plot.title = element_text(face = "bold"),
          plot.caption = element_text(size = 8, hjust = 0, colour = "grey30"),
          plot.background = element_rect(fill = "white", colour = NA))
  if (facet) {
    p <- p + facet_wrap(~ group, nrow = 2) + guides(colour = "none", fill = "none")
  }
  p
}

p_overlay <- make_plot(facet = FALSE)
p_facets  <- make_plot(facet = TRUE)

ggsave(paste0(result_path, "Figure_ext_event_public_relative_overlay.png"), p_overlay,
       width = 9, height = 5.5, dpi = 300, bg = "white")
ggsave(paste0(result_path, "Figure_ext_event_public_relative_overlay.pdf"), p_overlay,
       width = 9, height = 5.5)
ggsave(paste0(result_path, "Figure_ext_event_public_relative_facets.png"), p_facets,
       width = 9, height = 6.5, dpi = 300, bg = "white")
ggsave(paste0(result_path, "Figure_ext_event_public_relative_facets.pdf"), p_facets,
       width = 9, height = 6.5)

print(p_overlay)
print(p_facets)
message("Saved 4 figure files in ", result_path)
