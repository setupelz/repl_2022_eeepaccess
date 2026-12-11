# Reconstructed from public sources (helper). The 66 countries and 13 UN subregions of Table A1 (copied from the article; not derived).
subregion_a1 <- c(
  CUB = "Caribbean", DOM = "Caribbean", HTI = "Caribbean", JAM = "Caribbean",
  SLV = "Central America", GTM = "Central America", HND = "Central America", MEX = "Central America",
  NIC = "Central America", PAN = "Central America",
  KEN = "Eastern Africa", MWI = "Eastern Africa", MOZ = "Eastern Africa", SOM = "Eastern Africa",
  TZA = "Eastern Africa", UGA = "Eastern Africa", ZMB = "Eastern Africa", ZWE = "Eastern Africa",
  MNG = "Eastern Asia",
  PNG = "Melanesia",
  AGO = "Middle Africa", CMR = "Middle Africa", COG = "Middle Africa", GAB = "Middle Africa",
  LBY = "Northern Africa", MAR = "Northern Africa", SDN = "Northern Africa", TUN = "Northern Africa",
  ARG = "South America", BOL = "South America", BRA = "South America", CHL = "South America",
  COL = "South America", ECU = "South America", GUY = "South America", PRY = "South America",
  PER = "South America", SUR = "South America", URY = "South America", VEN = "South America",
  IDN = "South-Eastern Asia", MMR = "South-Eastern Asia", PHL = "South-Eastern Asia",
  THA = "South-Eastern Asia", VNM = "South-Eastern Asia",
  BWA = "Southern Africa", NAM = "Southern Africa", ZAF = "Southern Africa",
  BGD = "Southern Asia", IND = "Southern Asia", PAK = "Southern Asia", LKA = "Southern Asia",
  BFA = "Western Africa", CIV = "Western Africa", GMB = "Western Africa", GHA = "Western Africa",
  GIN = "Western Africa", GNB = "Western Africa", LBR = "Western Africa", MLI = "Western Africa",
  NER = "Western Africa", NGA = "Western Africa", SEN = "Western Africa", SLE = "Western Africa",
  TGO = "Western Africa",
  SYR = "Western Asia")
iso_a1 <- names(subregion_a1)
stopifnot(length(iso_a1) == 66, length(unique(subregion_a1)) == 13)
# Countries labelled in Fig. 4 that are not in Table A1 (Algeria, Congo Dem. Rep., Costa Rica, Jordan).
iso_fig4_extra <- c("DZA", "COD", "CRI", "JOR")
