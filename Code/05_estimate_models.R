# Reconstructed from public sources: Table 1 (Models 1 to 7), Table A2, Table A3, Fig. A2 and Fig. A3.
# The authors ran these in Stata; their do-file is not in the archive. This script reproduces
# Stata's conventions where they affect printed numbers:
#   - `reg y x i.subregion i.year, vce(cluster country)`: OLS with subregion and year dummies, the
#     constant is the base-level intercept (first subregion, first year), clustered SEs with the
#     small-sample factor G/(G-1) * (N-1)/(N-K) (sandwich::vcovCL type "HC1");
#   - AIC as `estat ic`: -2 lnL + 2k, k = estimated coefficients (R's AIC(lm) adds 1 for sigma);
#   - Table A3 (1) `xtreg, fe vce(cluster)`: constant = grand mean of y minus grand means of x times b;
#   - Table A3 (2) `xtreg, re vce(cluster)`: Swamy-Arora random effects (plm), clustered SEs;
#   - Table A3 (3) `reg ..., vce(robust)`: HC1 SEs, not clustered;
#   - Fig. A3 `margins, at(qog=(40(5)90) policy=(0 1))`: average predictions with delta-method 95% CIs.
# Inputs: Data/processed/panel.csv (Code/02_build_country_panel.R), Data/processed/policy_first_year.csv
# (Code/04_code_policy_indicator.R, a PROXY for the authors' IEA coding: Models 6 and 7, Table A3 and
# Fig. A3 depend on it).
# Outputs (Manuscript/Tables/, Manuscript/Figures/):
#   table1_regressions.csv, tableA2_summary_statistics.csv, tableA3_additional_specifications.csv,
#   figA2_correlations.csv, figA2_correlations.png, figA3_margins.csv, figA3_margins.png
suppressPackageStartupMessages({ library(dplyr); library(ggplot2); library(sandwich); library(plm) })
tab <- file.path("Manuscript", "Tables"); fig <- file.path("Manuscript", "Figures")
dir.create(tab, recursive = TRUE, showWarnings = FALSE); dir.create(fig, recursive = TRUE, showWarnings = FALSE)

d <- read.csv(file.path("Data", "processed", "panel.csv"))
pf <- read.csv(file.path("Data", "processed", "policy_first_year.csv"))
d <- d %>% left_join(pf %>% select(iso3c, first_year), by = "iso3c") %>%
  mutate(policy = as.integer(!is.na(first_year) & year >= first_year),
         L_policy = as.integer(!is.na(first_year) & year - 1 >= first_year),
         L_polqog = L_policy * L_qog,
         subregion = factor(subregion), year_f = factor(year), iso3c = factor(iso3c))

rhs <- list(
  m1 = "L_qog",
  m2 = "L_lgdp",
  m3 = "L_lgdp + L_prul + L_den + L_lpop + L_pol",
  m4 = "L_qog + L_lgdp + L_prul + L_den + L_lpop + L_pol",
  m5 = "L_qog + L_lgdp + L_den + L_lpop + L_pol",
  m6 = "L_qog + L_lgdp + L_den + L_lpop + L_pol + L_policy",
  m7 = "L_qog + L_lgdp + L_den + L_lpop + L_pol + L_policy + L_polqog")
label <- c(L_qog = "QoG", L_lgdp = "log(GDPpc)", L_prul = "Share Rural Pop", L_den = "Pop Density",
           L_lpop = "log(Pop)", L_pol = "Democracy Level", L_policy = "Electrification Policy",
           L_polqog = "Policy x QoG", `(Intercept)` = "Constant")
stata_aic <- function(m) -2 * as.numeric(logLik(m)) + 2 * m$rank
tidy <- function(m, V, model) {
  b <- coef(m); s <- sqrt(diag(V))[names(b)]
  keep <- names(b) %in% names(label)
  data.frame(model = model, term = label[names(b)[keep]], estimate = unname(b[keep]), se = unname(s[keep]),
             p = unname(2 * pt(-abs(b[keep] / s[keep]), df = nlevels(droplevels(m$model$iso3c)) - 1)))
}

out <- list(); fits <- list()
for (k in names(rhs)) {
  f <- as.formula(paste("rur ~", rhs[[k]], "+ subregion + year_f"))
  m <- lm(f, data = d); m$model$iso3c <- d$iso3c
  V <- vcovCL(m, cluster = ~iso3c, type = "HC1")
  fits[[k]] <- list(m = m, V = V)
  t <- tidy(m, V, k)
  # Stata's p-values for vce(cluster) use t with G-1 degrees of freedom
  out[[k]] <- rbind(t, data.frame(model = k, term = c("Observations", "AIC"), estimate = c(nobs(m), stata_aic(m)), se = NA, p = NA))
}
t1 <- bind_rows(out)
write.csv(t1, file.path(tab, "table1_regressions.csv"), row.names = FALSE)

# Table A2: summary statistics over the estimation sample: the outcome at t, the regressors as
# entered (lagged). The published extremes for density (1239.73) and log GDP pc (9.65) equal the
# lagged values, not the contemporaneous ones (1252.56, 9.66); the table truncates to two decimals.
a2 <- bind_rows(lapply(c(rur = "rur", prul = "L_prul", den = "L_den", lpop = "L_lpop", lgdp = "L_lgdp", qog = "L_qog", pol = "L_pol"),
  function(v) data.frame(variable = sub("^L_", "", v), mean = mean(d[[v]], na.rm = TRUE), sd = sd(d[[v]], na.rm = TRUE), min = min(d[[v]], na.rm = TRUE), max = max(d[[v]], na.rm = TRUE), n_nonmissing = sum(!is.na(d[[v]]))))) %>%
  mutate(n = nrow(d))
write.csv(a2, file.path(tab, "tableA2_summary_statistics.csv"), row.names = FALSE)

# Table A3
x3 <- c("L_qog", "L_lgdp", "L_den", "L_pol", "L_policy", "L_polqog")
f_fe <- as.formula(paste("rur ~", paste(x3, collapse = " + "), "+ year_f + iso3c"))
m_fe <- lm(f_fe, data = d)
V_fe <- vcovCL(m_fe, cluster = ~iso3c, type = "HC1")
X <- model.matrix(~ . - 1, data = d[, x3]); Yd <- model.matrix(~ year_f, data = d)[, -1, drop = FALSE]
b_fe <- coef(m_fe)[c(x3, colnames(Yd))]
cons_fe <- mean(d$rur) - sum(colMeans(cbind(X, Yd)) * b_fe)
pd <- pdata.frame(d, index = c("iso3c", "year"))
m_re <- plm(as.formula(paste("rur ~", paste(c(x3, "L_lpop"), collapse = " + "), "+ factor(year)")), data = pd, model = "random")
V_re <- vcovHC(m_re, cluster = "group", type = "HC1")
m_rg <- lm(as.formula(paste("rur ~", paste(c(x3, "L_lpop"), collapse = " + "), "+ subregion + year_f")), data = d)
V_rg <- vcovHC(m_rg, type = "HC1")
mk <- function(b, V, model, extra) {
  s <- sqrt(diag(V))[names(b)]; keep <- names(b) %in% names(label)
  rbind(data.frame(model = model, term = label[names(b)[keep]], estimate = unname(b[keep]), se = unname(s[keep])), extra)
}
a3 <- bind_rows(
  mk(coef(m_fe)[x3], V_fe, "A3_1_countryFE",
     data.frame(model = "A3_1_countryFE", term = c("Constant", "Observations", "AIC"),
                estimate = c(cons_fe, nobs(m_fe), NA), se = NA)),
  mk(coef(m_re)[c(x3, "L_lpop", "(Intercept)")], V_re, "A3_2_RE",
     data.frame(model = "A3_2_RE", term = "Observations", estimate = nrow(d), se = NA)),
  mk(coef(m_rg)[c(x3, "L_lpop", "(Intercept)")], V_rg, "A3_3_regionalFE_robust",
     data.frame(model = "A3_3_regionalFE_robust", term = c("Observations", "AIC"), estimate = c(nobs(m_rg), stata_aic(m_rg)), se = NA)))
# xtreg, fe AIC (estat ic) uses the within-model log likelihood: k = slope coefficients + 1
r_w <- residuals(m_fe); n <- length(r_w); k_w <- length(x3) + ncol(Yd) + 1
a3$estimate[a3$model == "A3_1_countryFE" & a3$term == "AIC"] <- -2 * (-n / 2 * (log(2 * pi) + log(sum(r_w^2) / n) + 1)) + 2 * k_w
write.csv(a3, file.path(tab, "tableA3_additional_specifications.csv"), row.names = FALSE)

# Fig. A2: correlation matrix of the regressors (estimation sample, lagged values as used in the models)
cv <- c(QoG = "L_qog", `GDPpc(log)` = "L_lgdp", RurPop = "L_prul", PopDen = "L_den", `Pop(log)` = "L_lpop", Polity2 = "L_pol")
cm <- cor(d[, cv]); dimnames(cm) <- list(names(cv), names(cv))
cl <- as.data.frame(as.table(cm)) %>% setNames(c("row", "col", "r")) %>%
  filter(as.integer(row) > as.integer(col))
write.csv(cl, file.path(fig, "figA2_correlations.csv"), row.names = FALSE)
pA2 <- ggplot(cl, aes(col, factor(row, levels = rev(names(cv))), fill = r)) + geom_tile() +
  geom_text(aes(label = sprintf("%.2f", r))) +
  scale_fill_gradient2(low = "#4f7cc7", mid = "#f4f4f4", high = "#b5446e", limits = c(-1, 1)) +
  labs(x = NULL, y = NULL, fill = "r") + theme_minimal()
ggsave(file.path(fig, "figA2_correlations.png"), pA2, width = 6, height = 4.5, dpi = 150)

# Fig. A3: average predicted rural electrification over QoG, with and without a policy (Model 7)
m7 <- fits$m7$m; V7 <- fits$m7$V
grid <- expand.grid(qog = seq(40, 90, 5), policy = 0:1)
mm <- model.matrix(m7)
pr <- t(apply(grid, 1, function(g) {
  X <- mm; X[, "L_qog"] <- g[["qog"]]; X[, "L_policy"] <- g[["policy"]]; X[, "L_polqog"] <- g[["qog"]] * g[["policy"]]
  xb <- colMeans(X); est <- sum(xb * coef(m7)); se <- sqrt(drop(t(xb) %*% V7 %*% xb))
  c(estimate = est, lo = est - 1.96 * se, hi = est + 1.96 * se)
}))
a3m <- cbind(grid, pr) %>% mutate(policy = ifelse(policy == 1, "Electrification Policy", "No Policy"))
write.csv(a3m, file.path(fig, "figA3_policy_margins.csv"), row.names = FALSE)
pA3 <- ggplot(a3m, aes(qog, estimate, colour = policy, fill = policy)) +
  geom_ribbon(aes(ymin = lo, ymax = hi), alpha = 0.25, colour = NA) + geom_line() +
  labs(x = "QoG", y = "Electrification Prediction", colour = NULL, fill = NULL) + theme_bw() +
  theme(legend.position = "bottom")
ggsave(file.path(fig, "figA3_policy_margins.png"), pA3, width = 6, height = 4.5, dpi = 150)

print(t1 %>% mutate(across(c(estimate, se, p), ~ round(., 3))), row.names = FALSE)
