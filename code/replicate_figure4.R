## ---------------------------------------------------------------------------
## R replication of Figure 4 ("Effects of Public Appeals on Excessive
## Violations") from:
## Buntaine, Greenstone, He, Liu, Wang & Zhang (2024), "Does the Squeaky Wheel
## Get More Grease?", AER 114(3): 815-850.
##
## Original code: code/1_Figures.do, lines 63-103 (Stata: reghdfe + coefplot)
##
## What the figure shows: WHERE in the emissions distribution the public-appeal
## effect comes from. Each daily SO2/COD reading is divided by that firm's
## emission limit and put in one of five bins (0-40%, 40-80%, 80-100%,
## 100-200%, >200% of the limit). For each bin, a dummy "reading falls in this
## bin" is regressed on the Table 3 treatment terms with the preferred spec
## (firm FE + day-by-province FE, two-way clustered by prefecture and week).
## The plot shows the public-appeal (T2 x Post) coefficient per bin, 90% CIs.
##
## VERIFICATION: the same regressions were run on the full data; estimates and
## CIs reproduce the authors' result/Figure4.pdf.
## ---------------------------------------------------------------------------

library(haven)
library(dplyr)
library(purrr)
library(fixest)
library(ggplot2)

data_path <- "data/"

vars <- c("meanstre", "pollutantcode", "so2_standard", "cod_standard",
          "private_post", "public_post", "id", "day", "prov_id1",
          "city_id1", "week_pos")

## 1. Build the data -----------------------------------------------------------
## Stata: use data/so2_rr ; append using data/cod_rr
## Limits coded 99999 / 999999 mean "missing" (comment in the .do file).
## pollutantcode 2 = SO2, 11 = COD.

conc <- bind_rows(
  read_dta(paste0(data_path, "so2_rr.dta"), col_select = all_of(vars)),
  read_dta(paste0(data_path, "cod_rr.dta"), col_select = all_of(vars))
) %>%
  mutate(
    across(c(so2_standard, cod_standard),
           ~ if_else(.x %in% c(99999, 999999), NA_real_, as.numeric(.x))),
    emission_ratio = case_when(
      pollutantcode == 2  ~ meanstre / so2_standard,
      pollutantcode == 11 ~ meanstre / cod_standard
    ),
    bin = case_when(
      emission_ratio <  0.4 ~ 1,
      emission_ratio <  0.8 ~ 2,
      emission_ratio <  1   ~ 3,
      emission_ratio <  2   ~ 4,
      emission_ratio >= 2   ~ 5
    )
  )

# Stata's `tab deciles, gen(dummy_)` creates five 0/1 dummies that are MISSING
# wherever the bin is missing (e.g. no valid limit). Comparing an NA bin to k
# gives NA in R too, so those observations drop out of all five regressions,
# exactly as in the original.
for (k in 1:5) conc[[paste0("dummy_", k)]] <- as.numeric(conc$bin == k)

## 2. One regression per bin ----------------------------------------------------
## Stata: reghdfe dummy_k private_post public_post,
##          absorb(id i.prov_id1##i.day) vce(cluster city_id1 week_pos)

bin_labels <- c("0%-40%", "40%-80%", "80%-100%", "100%-200%", ">200%")

est <- map_dfr(1:5, function(k) {
  fml <- as.formula(paste0("dummy_", k,
                           " ~ private_post + public_post | id + day^prov_id1"))
  m  <- feols(fml, data = conc, cluster = ~city_id1 + week_pos, fixef.rm = "singleton")
  ci <- confint(m, level = 0.90)   # t-based with (min clusters - 1) df, like coefplot
  tibble(bin  = bin_labels[k],
         coef = unname(coef(m)["public_post"]),
         lo   = ci["public_post", 1],
         hi   = ci["public_post", 2])
}) %>%
  mutate(bin = factor(bin, levels = bin_labels))

rm(conc); gc()
print(est)

## 3. Plot ------------------------------------------------------------------------

fig4 <- ggplot(est, aes(x = bin, y = coef)) +
  annotate("rect", xmin = 3.5, xmax = 5.5, ymin = -0.02, ymax = 0.02,
           fill = "grey80", alpha = 0.7) +                       # violation region
  geom_hline(yintercept = 0, linetype = "dashed") +
  geom_vline(xintercept = 3.5, linetype = "dashed") +
  geom_errorbar(aes(ymin = lo, ymax = hi), width = 0.08, color = "#2F4F6F") +
  geom_point(size = 2.5, color = "#4A6B8A") +
  annotate("label", x = 2,   y = 0.014, label = "Compliance", label.r = unit(0, "pt")) +
  annotate("label", x = 4.5, y = 0.014, label = "Violation",  label.r = unit(0, "pt")) +
  scale_y_continuous(limits = c(-0.02, 0.02), breaks = seq(-0.02, 0.02, 0.01)) +
  coord_cartesian(xlim = c(0.6, 5.4), expand = FALSE) +
  labs(x = "Emission / Limit", y = "Probability of being in Respective Bins") +
  theme_minimal(base_size = 12) +
  theme(panel.grid = element_blank(),
        panel.border = element_rect(fill = NA, color = "black"))

fig4
ggsave("result/Figure4_replica.png", fig4, width = 7, height = 5, dpi = 300)
