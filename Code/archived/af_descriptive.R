# Load Necessary Packages ------------------------------------------------------

#install.packages("pacman")
library(pacman)

# tidyverse
p_load(dplyr, tidyr, purrr, ggplot2, ggrepel, patchwork, stringr, readr, forcats,
       ggalluvial, ggridges)

# misc
p_load(here, foreign, readstata13, srvyr, WDI, jrvFinance, modelsummary, gt,
       fixest, margins, sandwich, estimatr, magick, sjPlot)

# custom function, used to create "NA" data entries using the ESMAP 888 code or -ve values
naconvert <- function(x) {
  return(ifelse(x < 0 | x == 888 | x == "888", NA, x))
}

# custom function, used to convert "NA" data entries to zero, for conditional questions
natozero <- function(x) {
  return(ifelse(is.na(x), 0, x))
}

# custom function for weighted ecdf plots
source(here("R", "stat_ecdf_weighted.R"))

options(scipen = 999)

# Comparing AF and SDG indicators at national level (electricity) --------------

# Create barplots comparing CF and AF, and visualise missing data for transparency
allcountry_elec_nataf <- allcountries_cleaned %>%
  mutate(
    across(c(availability_af, elec_affordability_af, srv_af),
           ~case_when(
             elec_sdg == 0 ~ "Unserved",
             . == 1 ~ "Decent",
             . == 0 ~ "Not Decent",
             TRUE ~ "Missing"), .names = "{.col}_plot"),
    elec_SDG = factor(case_when(
      elec_sdg == 1 ~ "Served",
      elec_sdg == 0 ~ "Unserved"), levels = c("Unserved", "Missing", "Served")),
    elec_AF = factor(case_when(
      elec_af == 1 ~ "Decent",
      elec_af == 0 ~ "Not Decent",
      elec_sdg == 0 ~ "Unserved",
      TRUE ~ "Missing"), levels = c("Unserved", "Missing", "Not Decent", "Decent")),
    elec_SDGandAF = factor(case_when(
      elec_af == 1 & elec_sdg == 1 ~ "Served (CFandAF)",
      elec_sdg == 1 ~ "Served (CFonly)",
      elec_sdg == 0 ~ "Unserved"), levels = c("Unserved", "Served (CFonly)", "Served (CFandAF)")),
    Group = case_when(
      elec_SDGandAF == "Served (CFandAF)" ~ "NA",
      elec_SDGandAF == "Unserved" ~ "NA",
      elec_affordability_af_plot %in% c("Decent") & 
        availability_af_plot %in% c("Decent") & 
        srv_af_plot == "Not Decent" ~ "Services",
      elec_affordability_af_plot %in% c("Decent") & 
        availability_af_plot == "Not Decent" & 
        srv_af_plot %in% c("Decent") ~ "Availability",
      elec_affordability_af_plot == "Not Decent" & 
        availability_af_plot %in% c("Decent") & 
        srv_af_plot %in% c("Decent") ~ "Affordability",
      elec_AF == "Missing" & elec_SDG == "Served" ~ "Missing",
      TRUE ~ "Several"),
    Group = factor(Group, levels = c("Affordability", "Availability", "Services", "Several", "Missing")),
    Region = ifelse(rural == 1, "Rural", "Urban")
  ) 

# Create barplots comparing CF and AF, and visualise missing data for transparency
allcountry_elec_nataf %>%
  mutate(rural = ifelse(rural == 1, "Rural", "Urban")) %>% 
  group_by(Country, rural) %>% 
  summarise(elec_sdg = weighted.mean(elec_SDG == "Served",  na.rm = T),
            elec_afrel = weighted.mean(availability_af_plot == "Decent", na.rm = T)) %>% 
  ggplot(aes(elec_afrel, elec_sdg, label = Country)) +
  geom_point() + 
  geom_text_repel(colour = "Black") +
  geom_abline(linetype = 2) +
  coord_cartesian(xlim = c(0,1), ylim = c(0,1)) +
  scale_x_continuous(labels = scales::percent_format()) +
  scale_y_continuous(labels = scales::percent_format()) +
  facet_wrap(~rural) +
  theme_bw() +
  labs(x = "AF Reliable Supply Indicator (>= 16 hours)",
       y = "SDG 7.1.1. Electricity Access Indicator")
