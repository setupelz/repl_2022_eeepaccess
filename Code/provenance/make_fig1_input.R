# Optional step: rebuilds Data/fig1_input.csv from the deposited processed file.
# Run from the archive root: Rscript Code/provenance/make_fig1_input.R
#
# Input (not shipped; it holds household, area and survey-design identifiers):
#   Data/processed/allcountries_cleaned.csv from Pelz, Pachauri & Rao (2021),
#   Harvard Dataverse doi:10.7910/DVN/DP2V5I (md5 f993d865e9831661bfe2ec6fd069d12a).
#   Download it from https://doi.org/10.7910/DVN/DP2V5I into Data/processed/.
# Output: Data/fig1_input.csv, the 8 columns Figure 1 uses.
f <- file.path("Data", "raw", "allcountries_cleaned.csv")
if (!file.exists(f)) stop("Missing ", f, ". Download allcountries_cleaned.csv from https://doi.org/10.7910/DVN/DP2V5I")
d <- read.csv(f)
cols <- c("Country", "rural", "weight", "elec_sdg", "availability_af",
          "elec_affordability_af", "srv_af", "elec_af")
write.csv(d[, cols], file.path("Data", "raw", "fig1_input.csv"), row.names = FALSE)
