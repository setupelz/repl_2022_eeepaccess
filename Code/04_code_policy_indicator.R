# Reconstructed from public sources, as a PROXY: electrification-policy indicator for Table 1
# Models 6 and 7, Table A3 and Figures 3 and A3. The article coded the IEA Policies Database topics of
# November 2021; those topics are gone from the current database, and the Internet Archive holds too
# few 2021 policy pages to recover them (Code/03_rebuild_iea_policies_2021.R). This step instead codes
# a policy as an electrification policy when its title or description in the current database
# matches "electrification", "electricity access" or "access to electricity"; the first such year is
# the country's first policy. Outputs built on it do not reproduce the published values.
# Reads Data/raw/iea_policies_v3.json. Writes Data/processed/policy_first_year.csv.
suppressPackageStartupMessages({ library(dplyr) })
dir.create(file.path("Data", "processed"), recursive = TRUE, showWarnings = FALSE)
pol <- jsonlite::fromJSON(file.path("Data", "raw", "iea_policies_v3.json"), simplifyVector = FALSE)
pattern <- "electrification|electricity access|access to electricity"
strip <- function(x) if (is.null(x)) "" else gsub("<[^>]+>", " ", as.character(x))
rows <- list()
for (p in pol) {
  txt <- paste(strip(p$title), strip(p$description))
  yr <- suppressWarnings(as.integer(p$year))
  if (is.na(yr) || !grepl(pattern, txt, ignore.case = TRUE)) next
  for (c in p$countries) rows[[length(rows) + 1]] <- data.frame(iso3c = c$iso3, year = yr, title = strip(p$title))
}
m <- do.call(rbind, rows)
first <- m %>% group_by(iso3c) %>% arrange(year, .by_group = TRUE) %>%
  summarise(first_year = first(year), n_policies = n(), first_title = first(title), .groups = "drop")
write.csv(first, file.path("Data", "processed", "policy_first_year.csv"), row.names = FALSE)
cat("countries with a matching policy:", nrow(first), "\n")
