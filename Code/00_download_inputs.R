# Download step for the reconstruction (from public sources) of the regression analysis and Figures 2 to 4.
# Run from the archive root: Rscript Code/00_download_inputs.R   (about 2 minutes; about 95 MB)
#
# None of these files ships with the archive: QoG/ICRG and IEA terms bar redistribution,
# and the WDI and LivWell files are public and versioned at their source.
# Everything lands in Data/raw/ (git-ignored).
#
#   Data/raw/qog_std_ts_jan21.csv   QoG Standard Dataset, time series, version Jan21
#                                   (Teorell et al. 2021, doi:10.18157/qogstdjan21), the version the
#                                   article cites for icrg_qog and p_polity2.
#   Data/raw/wdi_202111.csv         World Development Indicators, archived vintage "2021 Nov"
#                                   (World Bank WDI Database Archives, API source 57), the five
#                                   series of Table A2, for the 66 Table A1 countries
#                                   and the four extra countries of Fig. 4.
#   Data/raw/livwell.csv            LivWell v1 (Belmin, Hoffmann, Elkasabi & Pichler 2022),
#                                   Zenodo doi:10.5281/zenodo.7277104, CC BY 4.0: sub-national DHS
#                                   estimates of household electricity access by rural/urban area.
#   Data/raw/iea_policies_v3.json   IEA Policies and Measures Database, full listing from
#                                   https://api.iea.org/v3/policies (current version, not the
#                                   November 2021 one; see README).
#   Data/raw/wb_countries.json      World Bank country metadata (names, regions), current.
#   Data/raw/OGHIST.xlsx            World Bank historical income classifications (Fig. 4 uses FY21,
#                                   the classification in force when the article was written).
#
# Placed by hand (no scriptable URL; GDL terms bar redistribution), used for Fig. 2's national lines:
#   Data/GDL-%-households-with-electricity-data_ALLCOUNTRY.xlsx, exported from globaldatalab.org/areadata.
dir.create(file.path("Data", "raw"), recursive = TRUE, showWarnings = FALSE)
options(timeout = 900)
raw <- function(f) file.path("Data", "raw", f)
get <- function(url, dest) {
  if (file.exists(dest)) { message("exists: ", dest); return(invisible()) }
  message("downloading ", url)
  utils::download.file(url, dest, mode = "wb", quiet = TRUE)
}

source(file.path("Code", "countries.R"))   # iso3 codes of the Table A1 countries

get("https://www.qogdata.pol.gu.se/dataarchive/qog_std_ts_jan21.csv", raw("qog_std_ts_jan21.csv"))
get("https://zenodo.org/records/7277104/files/livwell.csv?download=1", raw("livwell.csv"))
get("https://api.iea.org/v3/policies", raw("iea_policies_v3.json"))
get("https://api.worldbank.org/v2/country?format=json&per_page=400", raw("wb_countries.json"))
get("https://databankfiles.worldbank.org/public/ddpext_download/site-content/OGHIST.xlsx", raw("OGHIST.xlsx"))

# WDI archive, vintage 2021 Nov (the article cites WDI 2021; its sources were accessed 15 Nov 2021).
# Table A1 countries plus the four Fig. 4 shows that are not in Table A1.
if (!file.exists(raw("wdi_202111.csv"))) {
  series <- c("EG.ELC.ACCS.RU.ZS", "SP.RUR.TOTL.ZS", "EN.POP.DNST", "SP.POP.TOTL", "NY.GDP.PCAP.CD")
  rows <- list()
  for (s in series) {
    url <- sprintf(paste0("https://api.worldbank.org/v2/sources/57/country/%s/series/%s/",
                          "version/202111/time/all?format=json&per_page=5000"),
                   paste(c(iso_a1, iso_fig4_extra), collapse = ";"), s)
    message("WDI archive 202111: ", s)
    js <- jsonlite::fromJSON(url, simplifyVector = FALSE)
    stopifnot(js$pages == 1)
    for (r in js$source$data) {
      if (is.null(r$value)) next
      v <- setNames(vapply(r$variable, function(x) x$id, ""), vapply(r$variable, function(x) x$concept, ""))
      rows[[length(rows) + 1]] <- data.frame(iso3c = v[["Country"]], year = as.integer(sub("YR", "", v[["Time"]])),
                                             series = s, value = as.numeric(r$value))
    }
  }
  write.csv(do.call(rbind, rows), raw("wdi_202111.csv"), row.names = FALSE)
}
print(tools::md5sum(list.files(file.path("Data", "raw"), full.names = TRUE)))
