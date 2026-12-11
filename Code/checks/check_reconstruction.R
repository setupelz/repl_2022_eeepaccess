# Audit comparison: published values against the values reconstructed from public sources.
# Run from the archive root after run_all.R. Published values are copied from the revised manuscript
# (Table 1, Tables A2 and A3, Fig. A2 cell labels, Fig. 2 lines read off fig2_as_published.png, Fig. 3 text,
# Fig. 4 positions read off fig4_as_published.png).
# Output: Code/checks/reconstruction_vs_published.csv
suppressPackageStartupMessages(library(dplyr))
tab <- file.path("Manuscript", "Tables"); fig <- file.path("Manuscript", "Figures")
pub <- read.table(header = TRUE, stringsAsFactors = FALSE, text = "
item model term published
T1 m1 QoG 0.592
T1 m1 Constant 35.92
T1 m1 AIC 10996.2
T1 m2 log(GDPpc) 18.18
T1 m2 Constant -77.09
T1 m2 AIC 10664.4
T1 m3 log(GDPpc) 18.85
T1 m3 Share_Rural_Pop 0.0861
T1 m3 Pop_Density -0.00332
T1 m3 log(Pop) 2.300
T1 m3 Democracy_Level 0.0356
T1 m3 Constant -122.8
T1 m3 AIC 10636.8
T1 m4 QoG 0.347
T1 m4 log(GDPpc) 17.09
T1 m4 Share_Rural_Pop 0.0780
T1 m4 Pop_Density -0.00217
T1 m4 log(Pop) 2.530
T1 m4 Democracy_Level 0.0369
T1 m4 Constant -127.8
T1 m4 AIC 10582.1
T1 m5 QoG 0.349
T1 m5 log(GDPpc) 16.04
T1 m5 Pop_Density -0.00257
T1 m5 log(Pop) 2.372
T1 m5 Democracy_Level 0.0435
T1 m5 Constant -114.1
T1 m5 AIC 10583.1
T1 m6 QoG 0.338
T1 m6 log(GDPpc) 16.05
T1 m6 Electrification_Policy 1.892
T1 m6 Constant -112.6
T1 m6 AIC 10583.7
T1 m7 QoG 0.305
T1 m7 log(GDPpc) 16.19
T1 m7 Electrification_Policy -31.14
T1 m7 Policy_x_QoG 0.712
T1 m7 Constant -108.8
T1 m7 AIC 10571.5
A3 A3_1_countryFE QoG 0.188
A3 A3_1_countryFE log(GDPpc) 1.984
A3 A3_1_countryFE Electrification_Policy -25.46
A3 A3_1_countryFE Policy_x_QoG 0.646
A3 A3_1_countryFE AIC 8786.6
A3 A3_2_RE QoG 0.200
A3 A3_2_RE log(GDPpc) 7.025
A3 A3_2_RE Electrification_Policy -26.06
A3 A3_2_RE Policy_x_QoG 0.643
A3 A3_3_regionalFE_robust QoG 0.199
A3 A3_3_regionalFE_robust log(GDPpc) 16.31
A3 A3_3_regionalFE_robust Electrification_Policy -27.98
A3 A3_3_regionalFE_robust Policy_x_QoG 0.696
A3 A3_3_regionalFE_robust AIC 10607.1
")
pub$term <- gsub("_", " ", pub$term)
t1 <- read.csv(file.path(tab, "table1_regressions.csv")) %>% mutate(item = "T1")
a3 <- read.csv(file.path(tab, "tableA3_additional_specifications.csv")) %>% mutate(item = "A3")
reg <- pub %>% left_join(bind_rows(t1, a3) %>% select(item, model, term, regenerated = estimate),
                         by = c("item", "model", "term"))
n <- data.frame(item = c("T1", "A2"), model = "all", term = "Observations", published = 1274,
                regenerated = c(t1$estimate[t1$term == "Observations"][1], nrow(read.csv(file.path("Data", "processed", "panel.csv")))))

a2p <- data.frame(variable = c("rur", "prul", "den", "lpop", "lgdp", "qog", "pol"),
                  mean = c(44.51, 50.87, 106.9, 16.50, 7.35, 43, 3.92), sd = c(32.76, 20.17, 166.32, 1.49, .99, 11, 5.23),
                  min = c(.52, 5.38, 1.54, 13.06, 5.01, 5, -9), max = c(94.97, 88.54, 1239.73, 21.02, 9.65, 89, 10))
a2r <- read.csv(file.path(tab, "tableA2_summary_statistics.csv"))
a2 <- bind_rows(lapply(c("mean", "sd", "min", "max"), function(s)
  data.frame(item = "A2", model = s, term = a2p$variable, published = a2p[[s]], regenerated = a2r[[s]][match(a2p$variable, a2r$variable)])))

cp <- read.table(header = TRUE, text = "
row col published
GDPpc(log) QoG 0.23
RurPop QoG -0.14
PopDen QoG -0.03
Pop(log) QoG 0.02
Polity2 QoG 0.09
RurPop GDPpc(log) -0.76
PopDen GDPpc(log) -0.19
Pop(log) GDPpc(log) -0.18
Polity2 GDPpc(log) 0.34
PopDen RurPop 0.25
Pop(log) RurPop 0.16
Polity2 RurPop -0.23
Pop(log) PopDen 0.38
Polity2 PopDen 0.01
Polity2 Pop(log) -0.04")
cr <- read.csv(file.path(fig, "figA2_correlations.csv"))
fa2 <- cp %>% left_join(cr, by = c("row", "col")) %>%
  transmute(item = "FigA2", model = col, term = row, published, regenerated = r)

c3 <- read.csv(file.path(fig, "fig3_counts.csv"))
f3 <- data.frame(item = "Fig3", model = "2020", term = "first policies, non-OECD", published = 48,
                 regenerated = sum(c3$n[c3$year == 2020]))
f4p <- data.frame(term = c("PER", "MAR", "BGD", "BOL", "GHA", "MNG", "PNG", "IDN", "IND", "HND", "KEN"),
                  published = c(28.8, 28.5, 25.7, 23, 23, 21, 18.5, 18.6, 17.8, 16.5, 16.4))
f4r <- read.csv(file.path("Data", "processed", "fig4_values.csv"))
f4 <- f4p %>% mutate(item = "Fig4", model = "SD rural electrification", regenerated = f4r$sd_rur[match(term, f4r$iso3c)])

# Fig. 2 dashed national lines, read off fig2_as_published.png to about 1 point
f2p <- data.frame(term = c("BOL", "COL", "GAB", "IDN", "IND", "MAR", "NGA", "NIC", "PAK", "PER", "PHL", "VNM"),
                  published = c(55, 90, 30, 86, 56, 52, 32, 41, 82, 60, 73, 87))
f2r <- read.csv(file.path("Data", "processed", "fig2_values.csv")) %>% distinct(country_code, national)
f2 <- f2p %>% mutate(item = "Fig2", model = "national rural line", regenerated = f2r$national[match(term, f2r$country_code)])
out <- bind_rows(reg, n, a2, fa2, f2, f3, f4) %>%
  mutate(diff = regenerated - published, rel_diff = round(diff / abs(published), 3))
write.csv(out, file.path("Code", "checks", "reconstruction_vs_published.csv"), row.names = FALSE)
print(out %>% mutate(across(c(published, regenerated, diff), ~ signif(., 4))), row.names = FALSE)
