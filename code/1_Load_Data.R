## ---------------------------------------------------------------------------
## 1_Load_Data.R  --  load all datasets of the replication package for
## exploratory analysis (no regressions here).
##
## Usage:  source("code/0_Setup.R");  source("code/1_Load_Data.R")
##
## What you get in your R session:
##   dat            named list with the 19 SMALL files, fully loaded
##   <file name>    the same 19 data frames as separate objects (e.g. indus)
##   peek           named list with the first 1,000 rows of the 7 BIG files
##   file_overview  one row per file: size, rows, columns, loaded or not
##   dictionary     one row per variable: file, name, label, type
##   load_big()     function to load a big file (selected columns only)
##   (the dictionary is also saved to result/data_dictionary.csv)
##
## MEMORY: you have 16 GB. The 7 big files together are ~4 GB on disk and
## several times that in RAM, so they are NOT loaded by default. Look at the
## peek first, then load only what you need with load_big(), e.g.
##   viol <- load_big("violation_rr")           # default columns (17 of 34)
##   so2  <- load_big("so2_rr", cols = c("id1", "day", "meanstre"))
## or set LOAD_BIG below.
##
## HOW THE FILES RELATE (tested 27 Nov 2026) -- IMPORTANT
## The firm, city and province codes were re-created separately in each file
## (egen group() on encrypted names), so you CANNOT merge arbitrary files.
##   * Linkable on `id` (firm), identical city_id1 / prov_id1:
##       violation_rr  <->  citizen_data  <->  verified_data
##       so2_rr        <->  cod_rr   (1,270 firms appear in both; id1 = pipe)
##   * NOT linkable to the above (own numbering): flow_data, abnormal_data,
##     indus, penalty_before_*, violation_before, ... -> analyse each on its own.
##   * Province / city codes have no names or value labels, and the same
##     number means a different place in unlinkable files. Within ONE file
##     every city belongs to exactly one province.
## Treatment-arm dummies (public, private, weibo, ...) and `post` are copied
## into every main panel, so no merge is needed. firm_group == 7 is the control
## arm; haven::as_factor(firm_group) shows the names of all arms.
## ---------------------------------------------------------------------------

if (!exists("data_files")) source("code/0_Setup.R")
check_project_root()

## Settings ---------------------------------------------------------------------

# Big files to load right away (default: none). Example: c("violation_rr")
LOAD_BIG <- character(0)

big_files <- c("violation_rr", "so2_rr", "cod_rr", "verified_data",
               "citizen_data", "abnormal_data", "flow_data")
small_files <- setdiff(data_files, big_files)

# Default column sets for load_big(): the design variables plus the outcome.
# (use cols = NULL to get ALL columns of a file)
default_cols <- list(
  violation_rr = c("id", "city_id1", "prov_id1", "firm_group", "day", "week_pos",
                   "post", "count", "public", "private", "public_post",
                   "private_post", "soe", "consumer", "high_pre", "incentive",
                   "high"),
  so2_rr = c("id", "id1", "city_id1", "prov_id1", "firm_group", "day", "week_pos",
             "post", "pollutantcode", "meanstre", "so2_standard", "cod_standard",
             "firm_intensity", "public_post", "private_post", "soe", "consumer",
             "high_pre", "incentive", "high")
)
default_cols$cod_rr <- default_cols$so2_rr

load_big <- function(name, cols = "default", n_max = Inf) {
  stopifnot(name %in% big_files)
  if (identical(cols, "default")) cols <- default_cols[[name]]   # NULL = all columns
  t0 <- Sys.time()
  x  <- load_dta(name, cols = cols, n_max = n_max)
  message(name, ": ", format(nrow(x), big.mark = ","), " rows x ", ncol(x),
          " columns, ", format(object.size(x), units = "MB"), " in RAM (",
          round(as.numeric(difftime(Sys.time(), t0, units = "secs"))), " s)")
  x
}

## 1. Small files: load fully ---------------------------------------------------
dat <- setNames(vector("list", length(small_files)), small_files)
for (f in small_files) dat[[f]] <- load_dta(f)
list2env(dat, envir = globalenv())      # also available as separate objects

## 2. Big files: peek at the first 1,000 rows (reads only the start of the file) --
peek <- setNames(lapply(big_files, load_dta, n_max = 1000), big_files)

## 3. Optionally load some big files completely ---------------------------------
big_loaded <- list()
for (f in LOAD_BIG) {
  big_loaded[[f]] <- load_big(f)
  assign(f, big_loaded[[f]], envir = globalenv())
}

## 4. File overview and data dictionary -----------------------------------------
first_rows <- c(dat, peek)               # one small data frame per file
size_mb    <- round(file.size(file.path(data_path, paste0(data_files, ".dta"))) / 1e6, 1)

file_overview <- data.frame(
  file    = data_files,
  size_MB = size_mb,
  n_rows  = vapply(data_files, function(f) {
    if (f %in% small_files) nrow(dat[[f]])
    else if (f %in% names(big_loaded)) nrow(big_loaded[[f]])
    else NA_integer_
  }, integer(1)),
  n_cols  = vapply(data_files, function(f) ncol(first_rows[[f]]), integer(1)),
  loaded  = ifelse(data_files %in% c(small_files, names(big_loaded)), "full",
                   "peek (1,000 rows)"),
  row.names = NULL, stringsAsFactors = FALSE
)

dictionary <- do.call(rbind, lapply(data_files, function(f) {
  x <- first_rows[[f]]
  data.frame(
    file         = f,
    variable     = names(x),
    label        = vapply(x, function(v) {
                     l <- attr(v, "label", exact = TRUE); if (is.null(l)) "" else as.character(l)
                   }, character(1)),
    type         = vapply(x, function(v) class(v)[1], character(1)),
    value_labels = vapply(x, function(v) !is.null(attr(v, "labels", exact = TRUE)), logical(1)),
    row.names = NULL, stringsAsFactors = FALSE
  )
}))

# Semicolon-separated (write.csv2) so that Excel with German regional settings
# opens it in columns. Read back with read.csv2().
write.csv2(dictionary, file.path(result_path, "data_dictionary.csv"),
           row.names = FALSE, fileEncoding = "UTF-8")

print(file_overview, row.names = FALSE)
message("\nLoaded ", length(small_files), " small files into `dat` (+ separate objects), ",
        "peeked at ", length(big_files), " big files (`peek`).\n",
        "Dictionary with ", nrow(dictionary), " variables: `dictionary` / ",
        file.path(result_path, "data_dictionary.csv"))
