## ---------------------------------------------------------------------------
## Master.R  --  R counterpart of code/Master.do
##
## Replication of Buntaine, Greenstone, He, Liu, Wang & Zhang (2024), "Does the
## Squeaky Wheel Get More Grease? The Direct and Indirect Effects of Citizen
## Participation on Environmental Governance in China," AER 114(3): 815-850.
##
## Runs the R replication scripts in order:
##   replicate_table2.R   Table 2 (balance test), descriptives, Figure 1
##   replicate_table3.R   Table 3 (main results)
##   replicate_table4.R   Table 4 (heterogeneity)
##   replicate_figure3.R  Figure 3 (event studies)
##   replicate_figure4.R  Figure 4 (effects on excessive violations)
##
## Usage: open "Replication Paper.Rproj" in RStudio (sets the working directory
## to the project root), then run  source("code/Master.R")
##
## Notes
##  * Each script is run in its own environment, so the big data frames of one
##    script (violation_rr.dta alone is ~1 GB) are freed before the next starts.
##  * If a script fails, the error is logged and the next script still runs.
##  * Tables 5-7, Appendix tables A1-A14 and Figures 5, A1-A4 of the original
##    .do files have not been translated to R (not needed for the assignment).
##  * replicate_table2.R writes two CSV files (table2_full_replication.csv,
##    descriptive_statistics_table.csv) to the project root, not to result/.
## ---------------------------------------------------------------------------

## 0. Choose what to run -----------------------------------------------------
RUN <- c(table2  = TRUE,
         table3  = TRUE,
         table4  = TRUE,
         figure3 = TRUE,
         figure4 = TRUE)

scripts <- c(table2  = "code/replicate_table2.R",
             table3  = "code/replicate_table3.R",
             table4  = "code/replicate_table4.R",
             figure3 = "code/replicate_figure3.R",
             figure4 = "code/replicate_figure4.R")

## 1. Setup (packages, paths, helpers) ----------------------------------------
if (!file.exists("code/0_Setup.R")) {
  stop("Working directory is '", getwd(), "'. Open 'Replication Paper.Rproj' in ",
       "RStudio so that the working directory is the project root.", call. = FALSE)
}
source("code/0_Setup.R")
check_project_root()
check_data_files()

## 2. Run the scripts ---------------------------------------------------------
to_run <- names(scripts)[RUN[names(scripts)]]
run_log <- data.frame(script = to_run, status = NA_character_, minutes = NA_real_,
                  stringsAsFactors = FALSE)

for (i in seq_along(to_run)) {
  nm <- to_run[i]
  message("\n=== [", i, "/", length(to_run), "] ", scripts[[nm]], " ===")
  t0  <- Sys.time()
  res <- tryCatch({
    source(scripts[[nm]], local = new.env(parent = globalenv()), echo = FALSE)
    "OK"
  }, error = function(e) paste("ERROR:", conditionMessage(e)))
  run_log$status[i]  <- res
  run_log$minutes[i] <- round(as.numeric(difftime(Sys.time(), t0, units = "mins")), 1)
  invisible(gc())
}

## 3. Summary and session info ------------------------------------------------
message("\n=== Summary ===")
print(run_log, row.names = FALSE)
write.csv(run_log, file.path(result_path, "master_run_log.csv"), row.names = FALSE)
writeLines(capture.output(sessionInfo()), file.path(result_path, "session_info.txt"))
message("Run log and session info written to '", result_path, "'.")
