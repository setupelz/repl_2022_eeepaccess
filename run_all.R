# Runs every step for Pelz, Brutschin & Pachauri (2022), EEEP 11(1), doi:10.5547/2160-5890.11.1.spel.
# Usage, from the archive root:
#   Rscript Code/00_download_inputs.R   public inputs into Data/raw/ (about 2 minutes)
#   Rscript run_all.R                   about 3 minutes
# Step 01 (Figure 1) runs the authors' archived code. Steps 02 to 06 are reconstructed from public
# sources (README.md). They are skipped with a message when Data/raw/ lacks the downloaded inputs.
# Step 03 (IEA policy pages from the Internet Archive) is not run here: its output,
# Data/raw/iea_policies_wayback_2021.csv, ships, and the crawl takes hours.
run <- function(s) {
  cat("\n== ", s, "\n")
  if (system2(file.path(R.home("bin"), "Rscript"), s) != 0) stop(s, " failed")
}
run("Code/01_plot_fig1.R")
need <- file.path("Data", "raw", c("qog_std_ts_jan21.csv", "wdi_202111.csv", "livwell.csv",
                                    "iea_policies_v3.json", "wb_countries.json", "OGHIST.xlsx"))
if (!all(file.exists(need))) {
  message("Steps 02 to 06 skipped: run Rscript Code/00_download_inputs.R first (missing: ",
          paste(basename(need[!file.exists(need)]), collapse = ", "), ")")
} else {
  for (s in c("Code/02_build_country_panel.R", "Code/04_code_policy_indicator.R",
              "Code/05_estimate_models.R", "Code/06_plot_figs_2_3_4.R",
              "Code/checks/check_fig1.R", "Code/checks/check_reconstruction.R")) run(s)
}
