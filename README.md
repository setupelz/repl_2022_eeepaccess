# Conceptual and Institutional Prerequisites for Guiding Equitable Progress Towards Universal Rural Electrification

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25122638.svg)](https://doi.org/10.5281/zenodo.25122638)

Archived on Zenodo: https://doi.org/10.5281/zenodo.25122638 (all versions).

Replication archive for Pelz, S., Brutschin, E. and Pachauri, S. (2022). Conceptual and Institutional Prerequisites for Guiding Equitable Progress Towards Universal Rural Electrification. *Economics of Energy & Environmental Policy* 11(1). https://doi.org/10.5547/2160-5890.11.1.spel

The article names Harvard Dataverse doi:10.7910/DVN/UNPHF4 as its replication archive. How to cite: `CITATION.cff`. Replication notes: `REPLICATION.md`.

Figure 1 is made by the authors' archived R script. The regressions and Figures 2 to 4 were made in Stata; that code and its panel are not in this archive, and the scripts that regenerate them are reconstructed from public sources (`REPLICATION.md` says how close each output comes).

## Requirements

- R 4.2 (tested with R 4.2.3 on macOS, aarch64).
- Packages pinned in `renv.lock` (renv 1.0.7): `Rscript -e 'renv::restore()'`.

## Run

```
Rscript Code/00_download_inputs.R
Rscript run_all.R
```

From the archive root; about 5 minutes in all. Without the downloads, `run_all.R` makes Figure 1 and skips the other steps with a message. Figure 2's national lines need the Global Data Lab file placed by hand (Inputs); without it they fall back to World Bank values and the script says so. `Code/03_rebuild_iea_policies_2021.R` is not part of `run_all.R`: it rebuilds the shipped `Data/raw/iea_policies_wayback_2021.csv` from the Internet Archive and takes hours.

## Script to output

| Script | Output | Paper |
| --- | --- | --- |
| `Code/00_download_inputs.R` | `Data/raw/` (downloads) | Inputs |
| `Code/01_plot_fig1.R` (runs `Code/archived/af_descriptive.R` lines 14 to 23 and 27 to 86 unchanged) | `Manuscript/Figures/fig1_rural_urban_reliability_as_published.png` | Figure 1 as the archived code draws it (unweighted shares) |
| `Code/01_plot_fig1.R` | `Manuscript/Figures/fig1_rural_urban_reliability_updated.png` | Figure 1 with survey weights |
| `Code/01_plot_fig1.R` | `Manuscript/Figures/fig1_values.csv` | Figure 1 values, unweighted and weighted |
| `Code/02_build_country_panel.R` | `Data/processed/panel.csv`, `panel_full.csv` | Estimation panel |
| `Code/03_rebuild_iea_policies_2021.R` (not in `run_all.R`) | `Data/raw/iea_policies_wayback_2021.csv` | IEA policy pages as archived in late 2021 (record of the recovery attempt; not used by later steps) |
| `Code/04_code_policy_indicator.R` | `Data/processed/policy_first_year.csv` | Policy indicator (keyword proxy on the current IEA database) |
| `Code/05_estimate_models.R` | `Manuscript/Tables/table1_regressions.csv` | Table 1 |
| `Code/05_estimate_models.R` | `Manuscript/Tables/tableA2_summary_statistics.csv`, `tableA3_additional_specifications.csv` | Tables A2, A3 |
| `Code/05_estimate_models.R` | `Manuscript/Figures/figA2_correlations.png`, `.csv` | Figure A2 |
| `Code/05_estimate_models.R` | `Manuscript/Figures/figA3_policy_margins.png`, `.csv` | Figure A3 |
| `Code/06_plot_figs_2_3_4.R` | `Manuscript/Figures/fig2_subnational_rural_electrification.png` | Figure 2 |
| `Code/06_plot_figs_2_3_4.R` | `Manuscript/Figures/fig3_electrification_policies.png`, `fig3_counts.csv` | Figure 3 |
| `Code/06_plot_figs_2_3_4.R` | `Manuscript/Figures/fig4_qog_vs_electrification_sd.png` | Figure 4 |
| `Code/checks/check_fig1.R` | `Code/checks/fig1_published_vs_regenerated.csv` | Published Figure 1 positions against regenerated values |
| `Code/checks/check_reconstruction.R` | `Code/checks/reconstruction_vs_published.csv` | Published against regenerated values: Tables 1, A2, A3, Figures 2, 3, 4, A2 |
| `Code/provenance/make_fig1_input.R` (optional; needs the Dataverse file) | `Data/raw/fig1_input.csv` | Input to Figure 1 |

## Layout

| Path | Contents |
| --- | --- |
| `run_all.R` | Runs steps 01, 02 and 04 to 06 and the checks |
| `Code/00_` to `Code/06_` | Steps in run order; 02 to 06 reconstructed from public sources |
| `Code/countries.R` | The 66 countries and 13 subregions of Table A1 |
| `Code/archived/` | The authors' archived Figure 1 script and the helper it sources, unchanged |
| `Code/provenance/` | Builds the shipped Figure 1 extract from the Dataverse file |
| `Code/checks/` | Comparisons with the published values; `published_figures/` holds the figures as published, `read_fig1_points.py` and `fig1_published_pixels.txt` read Figure 1's point positions |
| `Code/figA1_dag_dagitty.txt` | dagitty source of Appendix Figure A1 (paste into dagitty.net) |
| `Data/raw/` | Inputs: two shipped files, the rest downloaded or placed by hand |
| `Data/processed/` | Written by the steps, not shipped |
| `Manuscript/Figures/`, `Manuscript/Tables/` | Outputs, named by the paper's numbering |
| `renv.lock`, `renv/`, `.Rprofile` | Pinned R environment |

## Inputs

| File | Source | Version or DOI | Licence | Ships |
| --- | --- | --- | --- | --- |
| `Data/raw/fig1_input.csv` | 8 of 43 columns of `allcountries_cleaned.csv`, Pelz, Pachauri and Rao (2021), Replication Data for: Application of an alternative framework for measuring progress towards SDG 7.1 | doi:10.7910/DVN/DP2V5I (md5 of the source file `f993d865e9831661bfe2ec6fd069d12a`) | CC0 1.0 deposit; underlying World Bank ESMAP Multi-Tier Framework surveys (energydata.info) © World Bank, CC BY 4.0 (Niger: CC0) | yes |
| `Data/raw/allcountries_cleaned.csv` | as above | doi:10.7910/DVN/DP2V5I | as above | no (holds household, area and survey-design identifiers; download) |
| `Data/raw/iea_policies_wayback_2021.csv` | IEA Policies and Measures Database policy pages as captured by the Internet Archive (web.archive.org), capture nearest 15 Nov 2021 per policy: country, year, policy id, title, topics, archived URL | captures from 1 Sep 2021 to 28 Feb 2022 | IEA Policies and Measures Database © OECD/IEA | yes |
| `Data/raw/qog_std_ts_jan21.csv` | Teorell et al., QoG Standard Dataset, time series (`icrg_qog`, `p_polity2`), qogdata.pol.gu.se/dataarchive | Jan21, doi:10.18157/qogstdjan21, md5 `04c33038e612cad437fe2a489e9a3995` | QoG terms; ICRG (PRS Group) and Polity5 (Center for Systemic Peace) terms bar redistribution | no (download) |
| `Data/raw/wdi_202111.csv` | World Bank, World Development Indicators, WDI Database Archives (API source 57): EG.ELC.ACCS.RU.ZS, SP.RUR.TOTL.ZS, EN.POP.DNST, SP.POP.TOTL, NY.GDP.PCAP.CD | vintage 2021 Nov (`version/202111`) | CC BY 4.0 | no (download) |
| `Data/raw/livwell.csv` | Belmin, Hoffmann, Elkasabi and Pichler, LivWell: sub-national DHS indicators | doi:10.5281/zenodo.7277104, md5 `cc29155f5d0ba423d09964d69703321c` | CC BY 4.0 | no (download) |
| `Data/raw/GDL-%-households-with-electricity-data_ALLCOUNTRY.xlsx` | Global Data Lab, Area Database, "% households with electricity", all countries, total/urban/rural/sub-national (globaldatalab.org/areadata; exported through the site's download form) | exported Oct 2021 by the authors; a fresh export may differ | Global Data Lab terms of use (globaldatalab.org) | no (place by hand) |
| `Data/raw/iea_policies_v3.json` | IEA Policies and Measures Database, api.iea.org/v3/policies (current countries per policy, used to choose which archived pages to fetch) | current at download | IEA Policies and Measures Database © OECD/IEA | no (download) |
| `Data/raw/wb_countries.json` | World Bank country metadata, api.worldbank.org/v2/country | current at download | CC BY 4.0 | no (download) |
| `Data/raw/OGHIST.xlsx` | World Bank historical income classifications (FY21 column used) | current at download | CC BY 4.0 | no (download) |

## Licence

Code: MIT (`LICENSE`). `Data/raw/fig1_input.csv`: CC0 1.0, as in the Dataverse deposit; it is derived from the World Bank Multi-Tier Framework surveys, and the attribution in the input table applies to it. `Data/raw/iea_policies_wayback_2021.csv`: IEA Policies and Measures Database © OECD/IEA. `Manuscript/Figures/fig2_subnational_rural_electrification.png` shows LivWell data (Belmin, Hoffmann, Elkasabi and Pichler, doi:10.5281/zenodo.7277104, CC BY 4.0). Outputs built on the World Development Indicators are credited to the World Bank under CC BY 4.0.
