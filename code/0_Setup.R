## ---------------------------------------------------------------------------
## 0_Setup.R  --  R counterpart of code/0_Setup.do
##
## Replication of Buntaine, Greenstone, He, Liu, Wang & Zhang (2024), "Does the
## Squeaky Wheel Get More Grease? The Direct and Indirect Effects of Citizen
## Participation on Environmental Governance in China," AER 114(3): 815-850.
##
## What this file does (the Stata version only installed packages):
##   1. installs / loads the R packages used by the replication scripts
##   2. defines project paths and constants shared by all scripts
##   3. defines two small helpers: check_data_files() and load_dta()
##
## Usage: open "Replication Paper.Rproj" in RStudio (this sets the working
## directory to the project root), then run  source("code/0_Setup.R")
## -- or simply run code/Master.R, which calls this file first.
## ---------------------------------------------------------------------------

## 1. Packages ----------------------------------------------------------------

# Needed by the replication scripts (Tables 2-4, Figures 1, 3, 4)
pkgs_required <- c("haven",         # read Stata .dta files
                   "dplyr", "tidyr", "purrr",
                   "fixest",        # feols(): R's equivalent of Stata's reghdfe
                   "modelsummary",  # regression tables
                   "ggplot2", "scales")

# Only needed to export tables to .html / .docx (see replicate_table2.R, _table4.R)
pkgs_optional <- c("tinytable", "flextable", "pandoc")

repos <- getOption("repos")
if (is.null(repos) || is.na(repos["CRAN"]) || repos["CRAN"] == "@CRAN@") {
  options(repos = c(CRAN = "https://cloud.r-project.org"))
}

install_if_missing <- function(pkgs, optional = FALSE) {
  missing <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
  if (length(missing) == 0) return(invisible(character(0)))
  message("Installing missing packages: ", paste(missing, collapse = ", "))
  tryCatch(install.packages(missing),
           error = function(e) warning("install.packages() failed: ", conditionMessage(e)))
  still_missing <- missing[!vapply(missing, requireNamespace, logical(1), quietly = TRUE)]
  if (length(still_missing) > 0) {
    msg <- paste("Could not install:", paste(still_missing, collapse = ", "))
    if (optional) warning(msg, " (optional: only needed for some table exports)", call. = FALSE)
    else stop(msg, call. = FALSE)
  }
  invisible(still_missing)
}

install_if_missing(pkgs_required)
install_if_missing(pkgs_optional, optional = TRUE)

# Attach the packages every script uses. (modelsummary etc. are attached by the
# individual scripts that need them.)
suppressPackageStartupMessages({
  library(haven)
  library(dplyr)
  library(tidyr)
  library(purrr)
  library(fixest)
  library(ggplot2)
})

## 2. Paths and constants -----------------------------------------------------

# All scripts use paths relative to the project root, as in the .do files.
data_path   <- "data/"
result_path <- "result/"

# firm_group == 7 is the control arm (the .do files use `if firm_group == 7`).
# Use haven::as_factor(firm_group) to see the names of all 7 arms.
CONTROL_ARM <- 7

# The 26 Stata files of the replication package
data_files <- c(
  # main experimental panels (large)
  "violation_rr", "so2_rr", "cod_rr",
  "verified_data", "citizen_data", "abnormal_data", "flow_data",
  # pre-experiment baselines (one row per firm)
  "violation_before", "concentration_so2_before", "concentration_cod_before",
  "penalty_before_all", "penalty_before_gas", "penalty_before_water",
  "freq_vio", "indus", "pre_violation",
  # mechanism / context files
  "weibo_data", "private_data", "promotion_data", "citizen_promotion",
  "private_appeals_so2", "private_appeals_cod",
  "ambient_data", "ngo_data", "city_averge_rate", "violation_trend_gas_water"
)

## 3. Helpers ------------------------------------------------------------------

# Stop early if the script is not run from the project root.
check_project_root <- function() {
  if (!dir.exists(data_path) || !dir.exists("code")) {
    stop("Working directory is '", getwd(), "'.\n",
         "Open 'Replication Paper.Rproj' in RStudio (or setwd() to the project ",
         "folder that contains the 'code/' and 'data/' folders).", call. = FALSE)
  }
  dir.create(result_path, showWarnings = FALSE)
  invisible(TRUE)
}

# Report which of the 26 expected .dta files are missing from data/.
check_data_files <- function(verbose = TRUE) {
  paths   <- file.path(data_path, paste0(data_files, ".dta"))
  missing <- data_files[!file.exists(paths)]
  if (verbose) {
    if (length(missing) == 0) message("All ", length(data_files), " data files found in '", data_path, "'.")
    else warning("Missing data files: ", paste(missing, collapse = ", "), call. = FALSE)
  }
  invisible(missing)
}

# Read one Stata file. `cols` = character vector of columns to keep (strongly
# recommended for the big files, e.g. violation_rr.dta is ~1 GB with 34 columns);
# `n_max` = maximum number of rows (handy for a quick look).
load_dta <- function(name, cols = NULL, n_max = Inf) {
  file <- if (grepl("\\.dta$", name)) name else paste0(name, ".dta")
  path <- file.path(data_path, file)
  if (!file.exists(path)) stop("File not found: ", path, call. = FALSE)
  if (is.null(cols)) {
    haven::read_dta(path, n_max = n_max)
  } else {
    haven::read_dta(path, col_select = dplyr::all_of(cols), n_max = n_max)
  }
}
