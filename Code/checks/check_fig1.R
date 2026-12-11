# Check: published Fig. 1 positions against regenerated values. Run from the archive root after run_all.R: Rscript Code/checks/check_fig1.R
# Published Fig. 1 point positions (read from the revised-manuscript image,
# Code/checks/published_figures/fig1_as_published.png, 710x402 px, with Code/checks/read_fig1_points.py; gridlines: x 0% = 78 px (rural) / 401 px (urban), 2.87 px per pp;
# y 0% = 342 px, 2.97 px per pp) against the regenerated values in Manuscript/Figures/fig1_values.csv.
pub <- read.table(text = "
panel Country pub_x pub_y
Rural Zambia 1.7 16.5
Rural Ethiopia 5.9 44.4
Rural Rwanda 14.6 40.4
Rural Kenya 16.7 55.2
Rural Niger 20.2 50.5
Rural STP 23.0 54.9
Rural Honduras 43.6 74.7
Rural Nepal 52.6 91.2
Rural Myanmar 55.1 89.2
Rural Cambodia 66.2 93.3
Urban STP 22.6 53.5
Urban Niger 23.0 50.2
Urban Zambia 36.6 63.3
Urban Rwanda 40.1 65.0
Urban Kenya 63.1 86.2
Urban Myanmar 69.7 96.3
Urban Nepal 77.0 94.9
Urban Ethiopia 83.3 96.3
Urban Honduras 90.9 98.0
Urban Cambodia 93.4 98.3", header = TRUE)
v <- read.csv("Manuscript/Figures/fig1_values.csv")
m <- merge(pub, v, by.x = c("Country", "panel"), by.y = c("Country", "rural"))
m$dy_unw <- round(m$pub_y - m$elec_sdg_unw, 1)
m$dx_unw <- round(m$pub_x - m$elec_afrel_unw, 1)
out <- m[order(m$panel, m$pub_y), c("panel", "Country", "pub_y", "elec_sdg_unw", "elec_sdg_w", "dy_unw",
                                    "pub_x", "elec_afrel_unw", "elec_afrel_w", "dx_unw")]
options(width = 200); print(out, row.names = FALSE)
cat("max |dy| vs unweighted:", max(abs(out$dy_unw)), "\n")
write.csv(out, "Code/checks/fig1_published_vs_regenerated.csv", row.names = FALSE)
