# Figure 1: rural and urban electrification against reliable supply, ten MTF countries.
# Reads Data/raw/fig1_input.csv; runs the authors' archived script Code/archived/af_descriptive.R
# (its lines 14-23 and 27-86, unchanged; lines 1-12 install packages and line 25 sources a helper
# Figure 1 does not use). Writes Manuscript/Figures/fig1_rural_urban_reliability_as_published.png
# (archived code as written: unweighted shares), fig1_rural_urban_reliability_updated.png
# (survey-weighted) and fig1_values.csv (both sets of values, 20 rows).
suppressPackageStartupMessages({ library(dplyr); library(ggplot2); library(ggrepel) })
src <- readLines(file.path("Code", "archived", "af_descriptive.R"), warn = FALSE)
stopifnot(length(src) == 86)
run <- function(a, b) eval(parse(text = src[a:b]), envir = globalenv())
out <- file.path("Manuscript", "Figures")
dir.create(out, recursive = TRUE, showWarnings = FALSE)
for (f in file.path(out, c("fig1_rural_urban_reliability_as_published.png",
                           "fig1_rural_urban_reliability_updated.png", "fig1_values.csv"))) {
  if (file.exists(f)) file.remove(f)
}
cat("R:", R.version.string, "\n")

# The archived script expects `allcountries_cleaned` in the session. Data/raw/fig1_input.csv
# holds the columns it uses, taken from allcountries_cleaned.csv in doi:10.7910/DVN/DP2V5I
# (Code/provenance/make_fig1_input.R rebuilds it).
allcountries_cleaned <- read.csv(file.path("Data", "raw", "fig1_input.csv"))
run(14, 23)
run(27, 69)   # builds allcountry_elec_nataf
p_as_archived <- eval(parse(text = src[71:86]))
ggsave(file.path(out, "fig1_rural_urban_reliability_as_published.png"), p_as_archived,
       width = 7.1, height = 4.0, dpi = 150)

# weighted.mean() above is called without weights, so it returns unweighted shares.
fig1 <- allcountry_elec_nataf %>%
  mutate(rural = ifelse(rural == 1, "Rural", "Urban")) %>%
  group_by(Country, rural) %>%
  summarise(n = n(),
            elec_sdg_unw   = weighted.mean(elec_SDG == "Served", na.rm = T),
            elec_afrel_unw = weighted.mean(availability_af_plot == "Decent", na.rm = T),
            elec_sdg_w     = weighted.mean(elec_SDG == "Served", w = weight, na.rm = T),
            elec_afrel_w   = weighted.mean(availability_af_plot == "Decent", w = weight, na.rm = T),
            .groups = "drop") %>%
  mutate(across(starts_with("elec_"), ~round(100 * ., 1)))
write.csv(fig1, file.path(out, "fig1_values.csv"), row.names = FALSE)

p_corrected <- fig1 %>%
  ggplot(aes(elec_afrel_w / 100, elec_sdg_w / 100, label = Country)) +
  geom_point() + geom_text_repel(colour = "Black", seed = 1) + geom_abline(linetype = 2) +
  coord_cartesian(xlim = c(0, 1), ylim = c(0, 1)) +
  scale_x_continuous(labels = scales::percent_format()) +
  scale_y_continuous(labels = scales::percent_format()) +
  facet_wrap(~rural) + theme_bw() +
  labs(x = "AF Reliable Supply Indicator (>= 16 hours)", y = "SDG 7.1.1. Electricity Access Indicator")
ggsave(file.path(out, "fig1_rural_urban_reliability_updated.png"), p_corrected,
       width = 7.1, height = 4.0, dpi = 150)
print(as.data.frame(fig1))
print(sapply(c("dplyr", "ggplot2", "ggrepel", "scales"), function(p) as.character(packageVersion(p))))

