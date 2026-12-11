# Replication notes

Pelz, S., Brutschin, E. & Pachauri, S. (2022). Conceptual and Institutional Prerequisites for Guiding Equitable Progress Towards Universal Rural Electrification. *Economics of Energy & Environmental Policy* 11(1). https://doi.org/10.5547/2160-5890.11.1.spel

The repository has been audited and updated since publication. The following minor changes were identified.

The authors' replication archive for this article was checked against the revised manuscript of 10 December 2021 and the publisher's copyedited manuscript of 13 December 2021. The two have the same numbers and identical figures. The typeset article is behind the journal paywall and was not available for the check; its abstract is word for word the same as the manuscript's. Of the article's quantitative outputs, only Figure 1 has code and data in the authors' archive, and it was re-run from the archived code. The regression results and Figures 2 to 4 were reconstructed from public sources (below).

## Changes to results

**Figure 1 (rural and urban electrification against reliable supply, ten MTF countries).** The text describes both axes as the share of rural or urban households. The code computes them with `weighted.mean()` but passes no weights, so each point is an unweighted share of surveyed households. The Multi-Tier Framework surveys oversample some areas, and the survey weights are needed for a population share. The published y-axis values match the unweighted shares to within 0.3 percentage points for all 20 points. With survey weights, several points move by more than 20 percentage points.

Survey-weighted values (electrified share; share electrified with at least 16 hours of supply), against the published figure:

| Country, area | Published (approx.) | Survey-weighted |
| --- | --- | --- |
| Niger, rural | 50%; 20% | 11%; 6% |
| Rwanda, rural | 40%; 15% | 18%; 11% |
| Zambia, rural | 17%; 2% | 12%; 5% |
| Myanmar, rural | 89%; 55% | 85%; 31% |
| São Tomé and Príncipe, urban | 54%; 23% | 77%; 60% |
| Zambia, urban | 63%; 37% | 76%; 67% |
| Rwanda, urban | 65%; 40% | 79%; 60% |

The published points were read from the figure image; all 20 points are listed in `Code/checks/fig1_published_vs_regenerated.csv`, written by `Code/checks/check_fig1.R`.

The figure illustrates the sentence "not only are rural electrification rates much lower than urban electrification rates …, but … the supply reliability is lower among rural households as well". The abstract and Conclusion state that aggregate connection rates mask inadequate supply quality. With weights:
- the rural electrification share is below the urban share in all ten countries;
- the rural share of households with reliable supply is below the urban share in all ten;
- among electrified households, the reliable share is lower in rural areas in nine of ten countries. São Tomé and Príncipe is the exception (79% rural against 78% urban).

In the published figure, Niger (rural 50%, urban 50%) and São Tomé and Príncipe (rural 55%, urban 54%) show no rural electrification deficit. São Tomé and Príncipe also shows no rural reliability deficit (23% against 23%). The weighted figure therefore supports the sentence more clearly than the published one.

A second difference has no identified cause. The caption defines the horizontal axis as "the share of households that are both electrified and receiving at least 16 hours of supply per day", which is what the archived code computes. The published horizontal positions (reliable supply) are up to 21 percentage points lower than the archived code gives, even unweighted. Three of the 20 points match (Cambodia in both panels and Ethiopia urban). The published figure also uses country codes and drop lines that the archived script does not draw. The code that made the published figure is therefore not in the archive. The authors' saved R session histories were also checked; none of the alternative definitions tried there reproduces the published horizontal positions.

## Text and labels

- **Appendix Table A2:** "Log (Population, thousands)" has a mean of 16.50. That is the log of persons (about 15 million), not thousands.
- **Appendix Table A2:** population density is given as "people per sqm". The World Development Indicators series EN.POP.DNST is people per square kilometre of land area.
- **Figure 4** says it shows "countries in the sample". It labels four countries that are not among the 66 in Table A1 (Algeria, Congo Dem. Rep., Costa Rica, Jordan). It does not label 11 that are in Table A1: Argentina, Burkina Faso, Chile, Libya, Paraguay, Sri Lanka, Thailand, Tunisia, Uruguay, Venezuela and Vietnam. Chile is the country the text names as having the highest QoG.
- **Figure 4:** the caption gives the period for the standard deviation of rural electrification as 2000 to 2019. The plotted values match the standard deviation over all years from 1990 to 2019, for example Peru 28.8, Morocco 28.5 and Bangladesh 25.7. Over 2000 to 2019 these would be 26.3, 20.5 and 21.6.
- **Replication archive:** the acknowledgements say "A replication archive can be found here: https://doi.org/10.7910/DVN/UNPHF4." That Dataverse record has been an empty placeholder since December 2021.
- **Notation:** Equation (1) names the outcome RuralElecRate and Equation (2) names it RuralElecLevel. Equation (2) also skips coefficient β₄.

## Notes on method

- **Model 7 (Table 1):** the policy effect is −31.14 + 0.712 × QoG. It is zero at QoG ≈ 43.7, which is close to the sample mean of 43 (Table A2). Below a QoG of about 44, the model therefore predicts a lower rural electrification rate with an electrification policy than without one. Appendix Figure A3 plots only QoG from 40 to 90, so this range is not shown.
- **"An improvement in QoG by 10 units … around 3 percentage points (Models 4–7)":** in Model 7 the QoG coefficient (0.305) applies only where no electrification policy is in place. With a policy, it is 0.305 + 0.712 = 1.02 per unit.
- **Figure 1 reliable-supply axis:** households whose supply hours are missing count as "not reliable" in the numerator, and they stay in the denominator.
- **Sample size (Table 1):** Table 1 reports 1274 country-years. The reconstruction gives 1306 for the same 66 countries. The article drops "countries that have too few observations" without stating the threshold. The published Table A2 also includes observations, such as Uganda in 1999, that a strict one-year lag of the regressors excludes. The difference in sample size is small, and Models 1 to 5 keep their signs and significance.
- **Appendix Table A3, column 3** ("Regional FE, robust standard errors not clustered") is presented as a variant of the main specification. Its coefficients differ from Model 7 of Table 1 (QoG 0.199 against 0.305), which a change in standard errors alone would not produce, so a different grouping of regions was used. The table does not name it, and neither the 13 UN subregions of Table A1 nor the World Bank regions reproduce the column.

## Results reconstructed from public sources

The regression analysis and Figures 2 to 4 were made in Stata, and that code and its country-year panel are not in the archive. They have been reconstructed from the public sources the article names: the QoG Standard Dataset (January 2021 version), the World Development Indicators (November 2021 vintage), LivWell sub-national DHS estimates and Global Data Lab rural electrification rates. The reconstruction is approximate. Table A2 means are within 2.5% of the published values. Models 1 to 5 of Table 1 give the same signs and significance, with QoG coefficients of 0.36 against 0.35 in Models 4 and 5. Figures 2, 4 and A2 match the published figures closely. `Code/checks/reconstruction_vs_published.csv` lists every comparison.

The electrification-policy variable could not be rebuilt. The article coded it from the topics of the IEA Policies Database in November 2021, which the current database no longer has. The Internet Archive holds 1,038 IEA policy pages captured between September 2021 and February 2022. Of the 384 that concern non-OECD countries, only Brazil, China and India have a policy tagged "Electrification" or "Energy Access" in 2020 or earlier, against 48 countries in Figure 3 (`Data/raw/iea_policies_wayback_2021.csv`, `Code/03_rebuild_iea_policies_2021.R`). Models 6 and 7 of Table 1, Appendix Table A3 and Figures 3 and A3 are therefore regenerated with a keyword proxy from the current database, and they do not reproduce the published values: the Model 7 interaction is −0.43 against 0.71, and Figure 3 counts 42 countries by 2020 against 48. The findings that rest on these results (that the effect of electrification policies depends on the quality of government) could not be checked.

Appendix Figure A1 (the causal diagram) can be redrawn from its dagitty source in `Code/figA1_dag_dagitty.txt`.

## Changes made to run the archive

These are environment and path fixes only. No analysis code was changed.

- `Code/archived/af_descriptive.R` uses the object `allcountries_cleaned` but never reads it. `Code/01_plot_fig1.R` reads `Data/raw/fig1_input.csv`, the 8 columns Figure 1 uses from `allcountries_cleaned.csv`, the processed file deposited with the companion ERL 2021 paper (doi:10.7910/DVN/DP2V5I). `Code/provenance/make_fig1_input.R` rebuilds it from that file, byte for byte. The full file is not part of this repository, because it holds household, area and survey-design identifiers.
- The script's package header (`p_load` of 25 packages, which installs missing ones mid-run) and its `source()` of `stat_ecdf_weighted.R` (which loads `spatstat`) are skipped. Figure 1 uses neither.
- The survey-weighted Figure 1 adds `w = weight` to the two `weighted.mean()` calls. Both versions are written to `Manuscript/Figures/`: `fig1_rural_urban_reliability_as_published.png` (the archived code as written) and `fig1_rural_urban_reliability_updated.png` (survey-weighted).
