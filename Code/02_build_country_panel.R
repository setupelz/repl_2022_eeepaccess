# Reconstructed from public sources: country-year panel behind Table 1, Tables A2 and A3, Figs A2, A3 and 4.
# The authors' Stata panel and do-file are not in the archive; this script rebuilds the panel
# from the sources Table A2 names. Run from the archive root after Code/00_download_inputs.R.
#
# Rules, from the article's text and Table A2:
#   - countries: the 66 of Table A1 (Code/countries.R); subregion fixed effects use its 13 subregions;
#   - outcome: WDI EG.ELC.ACCS.RU.ZS, rural electrification (% of rural population), 1990 to 2019;
#   - controls: WDI SP.RUR.TOTL.ZS, EN.POP.DNST, log SP.POP.TOTL, log NY.GDP.PCAP.CD;
#     QoG icrg_qog x 100; QoG p_polity2. WDI vintage: archive "2021 Nov"; QoG: Standard TS Jan21;
#   - "All variables are lagged by one year": every right-hand variable enters at t-1. The lag is
#     taken as Stata's L. operator would on a panel holding only the country-years with an
#     outcome value: L.x is missing when year t-1 is not in the panel;
#   - "We drop countries from the sample after the year when they reach 95 percent electrification
#     of the rural population": implemented as dropping every country-year with a value >= 95
#     (Table A2 max is 94.97). A literal "drop all years after the first year >= 95" would remove
#     Libya and Suriname entirely (their first WDI values are 99.2 and 99.6), yet both are in Table A1.
# Choices the article does not state (named in README and Code/checks/reconstruction_vs_published.csv):
#   how "too few observations" was applied (not applied here), and the exact lag construction.
#
# Output: Data/processed/panel.csv (not shipped: holds ICRG-derived values, QoG terms).
suppressPackageStartupMessages({ library(dplyr); library(tidyr); library(readr) })
source(file.path("Code", "countries.R"))
dir.create(file.path("Data", "processed"), recursive = TRUE, showWarnings = FALSE)

qog <- read_csv(file.path("Data", "raw", "qog_std_ts_jan21.csv"),
                col_select = c(ccodealp, year, icrg_qog, p_polity2), show_col_types = FALSE, guess_max = 1e5) %>%
  filter(ccodealp %in% c(iso_a1, iso_fig4_extra)) %>%
  # QoG splits Sudan and Pakistan into pre/post-secession units with one iso3 code; take the one row with data
  group_by(iso3c = ccodealp, year) %>%
  summarise(across(c(icrg_qog, p_polity2), ~ if (all(is.na(.))) NA_real_ else max(., na.rm = TRUE)), .groups = "drop")

wdi <- read_csv(file.path("Data", "raw", "wdi_202111.csv"), show_col_types = FALSE) %>%
  pivot_wider(names_from = series, values_from = value) %>%
  transmute(iso3c, year, rur = EG.ELC.ACCS.RU.ZS, prul = SP.RUR.TOTL.ZS, den = EN.POP.DNST,
            pop = SP.POP.TOTL, gdppc = NY.GDP.PCAP.CD)

full <- full_join(wdi, qog, by = c("iso3c", "year")) %>%
  filter(iso3c %in% c(iso_a1, iso_fig4_extra)) %>%
  mutate(qog = 100 * icrg_qog, lgdp = log(gdppc), lpop = log(pop), pol = p_polity2,
         subregion = subregion_a1[iso3c]) %>%
  arrange(iso3c, year)

vars <- c("qog", "lgdp", "lpop", "prul", "den", "pol")
panel <- full %>%
  filter(iso3c %in% iso_a1, !is.na(rur)) %>%
  group_by(iso3c) %>%
  mutate(across(all_of(vars), ~ ifelse(dplyr::lag(year) == year - 1, dplyr::lag(.), NA_real_), .names = "L_{.col}")) %>%
  ungroup()

est <- panel %>%
  filter(year >= 1990, year <= 2019, rur < 95,
         if_all(all_of(paste0("L_", vars)), ~ !is.na(.))) %>%
  select(iso3c, subregion, year, rur, all_of(vars), all_of(paste0("L_", vars)))

write_csv(full %>% select(iso3c, subregion, year, rur, all_of(vars), pop), file.path("Data", "processed", "panel_full.csv"))
write_csv(est, file.path("Data", "processed", "panel.csv"))
cat("estimation sample:", nrow(est), "country-years,", n_distinct(est$iso3c), "countries,",
    min(est$year), "to", max(est$year), "\n")
