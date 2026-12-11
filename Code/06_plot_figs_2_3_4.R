# Reconstructed from public sources: Figures 2, 3 and 4. The authors' plotting code and inputs are not in the archive.
# Run from the archive root after Code/00_download_inputs.R, Code/02_build_country_panel.R and Code/04_code_policy_indicator.R.
#
# Fig. 2  Sub-national DHS rural electrification with 95% CIs against the national rural rate, for the
#         12 countries the published figure shows, latest DHS year in 2000 to 2010.
#         Input: LivWell v1 (Belmin et al. 2022, doi:10.5281/zenodo.7277104), ER_elec_rural_p and its SE.
#         LivWell is the published form of the harmonised sub-national DHS file the authors received
#         from its first author in October 2021. National line: Global Data Lab Area Database,
#         "% households with electricity", rural (GDLCODE <iso>tr), in the survey year: this matches
#         the published dashed lines (Gabon 30, Pakistan 82). GDL terms bar redistribution, so the
#         file is placed by hand (README, Inputs); without it the script falls back to WDI rural
#         electrification (archive 2021 Nov) and says so. Red: region's upper 95% bound below the line.
#         The country selection is the published one (hard-coded); the 25-95% screen in 2000 is
#         reported as a check in figure2_values.csv, not used to select.
# Fig. 3  Cumulative count of non-OECD countries with a first electrification policy, 2000 to 2020,
#         by World Bank region. Uses the PROXY coding of Code/04_code_policy_indicator.R.
# Fig. 4  QoG in 2018 against the SD of rural electrification, by World Bank income group (FY21,
#         OGHIST), point size log population; the 59 countries the published figure shows: Table A1
#         without the 11 it does not label, plus the four it labels that Table A1 lacks. The SD runs over all WDI years 1990 to 2019: that window reproduces the published
#         y-positions (Peru 28.8, Morocco 28.5, Bangladesh 25.7); 2000 to 2019 does not.
# Outputs: Manuscript/Figures/fig2_subnational_dhs.png, fig3_policies.png, fig4_qog_sd.png and
#          Manuscript/Tables/fig2_values.csv, fig3_counts.csv, fig4_values.csv
suppressPackageStartupMessages({ library(dplyr); library(tidyr); library(ggplot2); library(ggrepel); library(readr) })
source(file.path("Code", "countries.R"))
tab <- file.path("Manuscript", "Tables"); fig <- file.path("Manuscript", "Figures")
dir.create(tab, recursive = TRUE, showWarnings = FALSE); dir.create(fig, recursive = TRUE, showWarnings = FALSE)
full <- read_csv(file.path("Data", "processed", "panel_full.csv"), show_col_types = FALSE)
wbc <- jsonlite::fromJSON(file.path("Data", "raw", "wb_countries.json"))[[2]]
wb <- data.frame(iso3c = wbc$id, name = wbc$name, region = trimws(wbc$region$value), income = trimws(wbc$incomeLevel$value))

# ---- Fig. 2 ----
lw <- read_csv(file.path("Data", "raw", "livwell.csv"), show_col_types = FALSE,
               col_select = c(country_code, year, region_name_harmonized, ER_elec_rural_p, ER_elec_rural_p_se))
fig2_iso <- c("BOL", "COL", "GAB", "IDN", "IND", "MAR", "NGA", "NIC", "PAK", "PER", "PHL", "VNM")
gdl_file <- file.path("Data", "raw", "GDL-%-households-with-electricity-data_ALLCOUNTRY.xlsx")
if (file.exists(gdl_file)) {
  nat <- readxl::read_xlsx(gdl_file) %>% filter(GDLCODE == paste0(ISO_Code, "tr")) %>%
    pivot_longer(matches("^[0-9]{4}$"), names_to = "year", values_to = "national") %>%
    transmute(iso3c = ISO_Code, year = as.integer(year), national, national_source = "GDL")
} else {
  message("Fig. 2: ", gdl_file, " not found; national lines use WDI rural electrification instead")
  nat <- full %>% transmute(iso3c, year, national = rur, national_source = "WDI 2021 Nov")
}
f2 <- lw %>% filter(country_code %in% fig2_iso, !is.na(ER_elec_rural_p), year >= 2000, year <= 2010) %>%
  group_by(country_code) %>% filter(year == max(year)) %>% ungroup() %>%
  left_join(nat, by = c("country_code" = "iso3c", "year")) %>%
  mutate(lo = ER_elec_rural_p - 1.96 * ER_elec_rural_p_se, hi = ER_elec_rural_p + 1.96 * ER_elec_rural_p_se,
         lower = hi < national) %>%
  group_by(country_code) %>% arrange(desc(ER_elec_rural_p), .by_group = TRUE) %>% mutate(rank = row_number()) %>% ungroup()
screen <- nat %>% filter(year == 2000) %>% select(iso3c, rural_2000 = national)
write.csv(f2 %>% left_join(screen, by = c("country_code" = "iso3c")), file.path("Data", "processed", "fig2_values.csv"), row.names = FALSE)
p2 <- ggplot(f2, aes(rank, ER_elec_rural_p, colour = lower)) +
  geom_hline(aes(yintercept = national), linetype = 2) +
  geom_segment(aes(xend = rank, y = national, yend = ER_elec_rural_p), linetype = 2, alpha = 0.6) +
  geom_errorbar(aes(ymin = lo, ymax = hi), colour = "black", width = 0.3) +
  geom_line(colour = "#00BFC4") + geom_point() +
  geom_text(data = f2 %>% filter(rank == 1), aes(x = 0.6, y = national + 6, label = year), colour = "black", hjust = 0) +
  scale_colour_manual(values = c(`FALSE` = "#00BFC4", `TRUE` = "#F8766D"), guide = "none") +
  facet_wrap(~country_code, scales = "free_x") + coord_cartesian(ylim = c(0, 100)) +
  labs(x = NULL, y = "Rural electrification rate (sub-national 95% CI error-bars)") +
  theme_bw() + theme(axis.text.x = element_blank(), axis.ticks.x = element_blank())
ggsave(file.path(fig, "fig2_subnational_rural_electrification.png"), p2, width = 10, height = 8, dpi = 150)

# ---- Fig. 3 ----
oecd2021 <- c("AUS", "AUT", "BEL", "CAN", "CHL", "COL", "CRI", "CZE", "DNK", "EST", "FIN", "FRA", "DEU", "GRC",
              "HUN", "ISL", "IRL", "ISR", "ITA", "JPN", "KOR", "LVA", "LTU", "LUX", "MEX", "NLD", "NZL", "NOR",
              "POL", "PRT", "SVK", "SVN", "ESP", "SWE", "CHE", "TUR", "GBR", "USA")
pf <- read.csv(file.path("Data", "processed", "policy_first_year.csv"))
# World Bank regions as of 2021: Afghanistan and Pakistan in South Asia
wb21 <- wb %>% mutate(region = case_when(iso3c %in% c("AFG", "PAK") ~ "South Asia",
                                         grepl("^Middle East", region) ~ "Middle East & North Africa", TRUE ~ region))
f3 <- pf %>% inner_join(wb21, by = "iso3c") %>% filter(region != "Aggregates", !iso3c %in% oecd2021, first_year >= 2000, first_year <= 2020)
c3 <- expand.grid(year = 2000:2020, region = sort(unique(f3$region))) %>%
  rowwise() %>% mutate(n = sum(f3$region == region & f3$first_year <= year)) %>% ungroup()
write.csv(c3, file.path(fig, "fig3_counts.csv"), row.names = FALSE)
p3 <- ggplot(c3, aes(year, n, fill = region)) + geom_area(alpha = 0.8) +
  labs(x = NULL, y = "Enactment of Electrification Policies") + theme_minimal()
ggsave(file.path(fig, "fig3_electrification_policies.png"), p3, width = 9, height = 4.5, dpi = 150)

# ---- Fig. 4 ----
inc <- readxl::read_xlsx(file.path("Data", "raw", "OGHIST.xlsx"), sheet = "Country Analytical History", skip = 4)
inc <- data.frame(iso3c = inc[[1]], income_fy21 = c(L = "Low income", LM = "Lower middle income",
                                                    UM = "Upper middle income", H = "High income")[inc[["FY21"]]])
fig4_absent <- c("ARG", "BFA", "CHL", "LBY", "PRY", "LKA", "THA", "TUN", "URY", "VEN", "VNM")
f4 <- full %>% filter(!iso3c %in% fig4_absent) %>%
  group_by(iso3c) %>%
  summarise(sd_rur = sd(rur[year >= 1990 & year <= 2019], na.rm = TRUE),
            qog2018 = qog[year == 2018][1], lpop2018 = log(pop[year == 2018][1]), .groups = "drop") %>%
  left_join(wb %>% select(iso3c, name), by = "iso3c") %>% left_join(inc, by = "iso3c") %>%
  rename(income = income_fy21) %>% filter(!is.na(qog2018))
write.csv(f4, file.path("Data", "processed", "fig4_values.csv"), row.names = FALSE)
p4 <- ggplot(f4, aes(qog2018, sd_rur, label = name)) + geom_point(aes(size = lpop2018, colour = income)) +
  geom_text_repel(size = 3, seed = 1, max.overlaps = 30) +
  scale_colour_manual(values = c(`Low income` = "royalblue", `Lower middle income` = "lightskyblue",
                                 `Upper middle income` = "grey80", `High income` = "black")) +
  labs(x = "QoG in 2018", y = "SD of rural electrification within the sample", size = "Population size (log)",
       colour = "income") + theme_minimal()
ggsave(file.path(fig, "fig4_qog_vs_electrification_sd.png"), p4, width = 9, height = 5.5, dpi = 150)
cat("Fig 2 rows:", nrow(f2), " Fig 3 total 2020:", sum(c3$n[c3$year == 2020]), " Fig 4 countries:", nrow(f4), "\n")
