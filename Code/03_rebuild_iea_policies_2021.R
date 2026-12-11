# Reconstructed from public sources: the IEA Policies Database as it stood in late 2021,
# rebuilt from Internet Archive (Wayback Machine) captures of the policy pages.
# The article codes electrification policies from the IEA Policies Database (accessed Nov 2021).
# At that time each policy page listed its topics, among them "Electrification" and "Energy
# Access"; the current database no longer carries topics. This script recovers them.
#
# Steps:
#   1. CDX index (91 pages, about 50 s each): every capture of https://www.iea.org/policies/<id>-<slug>
#      (no query string, HTTP 200) between 1 Sep 2021 and 28 Feb 2022; per policy, the capture closest to 15 Nov 2021
#      (the date the article's sources were accessed).
#   2. Candidates: captured policies whose current record (Data/raw/iea_policies_v3.json) names at
#      least one non-OECD country, plus captured ids no longer in the current database.
#   3. Fetch each candidate's archived page (raw, `id_` form) with the system curl, 4 at a time,
#      1 s pause between batches; pages are cached outside the repository (environment variable IEA_WAYBACK_CACHE,
#      default: a folder in the session's temporary directory).
#   4. Parse the page's Country, Year and Topics fields.
# Output: Data/raw/iea_policies_wayback_2021.csv (shipped), one row per policy and country:
#   iso3c, country, year, policy_id, title, topics, electrification, energy_access, archived_url
# Run from the archive root: Rscript Code/03_rebuild_iea_policies_2021.R   (first run about 2 to 3 hours; reruns use the cache)
# Source: IEA Policies and Measures Database (c) OECD/IEA, via web.archive.org captures.
suppressPackageStartupMessages({ library(dplyr) })
cache <- Sys.getenv("IEA_WAYBACK_CACHE", file.path(tempdir(), "iea_wayback"))
dir.create(file.path(cache, "pages"), recursive = TRUE, showWarnings = FALSE)
oecd2021 <- c("AUS", "AUT", "BEL", "CAN", "CHL", "COL", "CRI", "CZE", "DNK", "EST", "FIN", "FRA", "DEU", "GRC",
              "HUN", "ISL", "IRL", "ISR", "ITA", "JPN", "KOR", "LVA", "LTU", "LUX", "MEX", "NLD", "NZL", "NOR",
              "POL", "PRT", "SVK", "SVN", "ESP", "SWE", "CHE", "TUR", "GBR", "USA")

# ---- 1. CDX index ----
# Requests go through the system curl: web.archive.org answers R's own HTTP client with 503.
UA <- "Mozilla/5.0 (compatible; replication-archive-fetch/1.0)"
fetch <- function(urls, dest) {   # fetches up to a few URLs in parallel; returns curl's exit status
  args <- c("-s", "-L", "--max-time", "180", "-A", shQuote(UA), "--parallel", "--parallel-max", "4",
            as.vector(rbind("-o", shQuote(dest), shQuote(urls))))
  system2("curl", args)
}
cdx_dir <- file.path(cache, "cdx"); dir.create(cdx_dir, showWarnings = FALSE)
base <- paste0("https://web.archive.org/cdx/search/cdx?url=iea.org/policies/&matchType=prefix",
               "&from=20210901&to=20220228")
# server-side filters time out on this index; status and query strings are filtered below
np_file <- file.path(cdx_dir, "num_pages.txt")
for (try in 1:60) {   # the Wayback Machine is at times "Temporarily Offline"
  if (file.exists(np_file) && grepl("^[0-9]+$", readLines(np_file, warn = FALSE)[1])) break
  fetch(paste0(base, "&showNumPages=true"), np_file)
  if (!grepl("^[0-9]+$", readLines(np_file, warn = FALSE)[1])) { message("CDX unavailable; retrying in 60 s"); Sys.sleep(60) }
}
np <- as.integer(readLines(np_file, warn = FALSE)[1])
if (is.na(np)) stop("Wayback CDX unavailable; rerun later")
for (i in seq_len(np) - 1) {
  f <- file.path(cdx_dir, sprintf("page_%03d.txt", i))
  for (try in 1:6) {
    if (file.exists(f) && !any(grepl("<html", readLines(f, warn = FALSE), fixed = TRUE))) break   # some index blocks are empty
    fetch(paste0(base, "&fl=original,timestamp,statuscode&page=", i), paste0(f, ".part"))
    ok <- file.exists(paste0(f, ".part")) && !any(grepl("<html", readLines(paste0(f, ".part"), warn = FALSE), fixed = TRUE))
    if (ok) file.rename(paste0(f, ".part"), f) else { unlink(paste0(f, ".part")); Sys.sleep(30 * try) }
    Sys.sleep(1)
  }
  if (!file.exists(f)) stop("CDX page ", i, " failed; rerun to resume")
}
cdx_file <- file.path(cdx_dir, "all_pages.txt")
writeLines(unlist(lapply(sprintf(file.path(cdx_dir, "page_%03d.txt"), seq_len(np) - 1), readLines, warn = FALSE)), cdx_file)
cdx <- read.table(cdx_file, col.names = c("original", "timestamp", "statuscode"), colClasses = "character",
                  fill = TRUE, quote = "", comment.char = "")
cdx <- cdx %>% filter(statuscode == "200") %>%
  mutate(policy_id = sub("^https?://(www\\.)?iea\\.org(:80)?/policies/([0-9]+)-.*$", "\\3", original)) %>%
  filter(grepl("^[0-9]+$", policy_id), !grepl("[?#]", original)) %>%
  mutate(dist = abs(as.numeric(difftime(as.POSIXct(timestamp, format = "%Y%m%d%H%M%S", tz = "UTC"),
                                        as.POSIXct("2021-11-15", tz = "UTC"), units = "days")))) %>%
  group_by(policy_id) %>% slice_min(dist, n = 1, with_ties = FALSE) %>% ungroup()

# ---- 2. candidates ----
cur <- jsonlite::fromJSON(file.path("Data", "raw", "iea_policies_v3.json"), simplifyVector = FALSE)
cur_iso <- setNames(lapply(cur, function(p) vapply(p$countries, function(x) x$iso3, "")),
                    vapply(cur, function(p) as.character(p$policyId), ""))
keep <- vapply(cdx$policy_id, function(id) {
  iso <- cur_iso[[id]]
  is.null(iso) || any(!iso %in% oecd2021)
}, logical(1))
cand <- cdx[keep, ] %>%
  mutate(archived_url = paste0("https://web.archive.org/web/", timestamp, "id_/", original),
         file = file.path(cache, "pages", paste0(policy_id, "_", timestamp, ".html")))
message(nrow(cdx), " policies captured; ", nrow(cand), " candidates")

# ---- 3. fetch ----
todo <- cand$file[!file.exists(cand$file)]
idx <- match(todo, cand$file)
for (b in split(idx, ceiling(seq_along(idx) / 4))) {
  tmp <- paste0(cand$file[b], ".part")
  fetch(cand$archived_url[b], tmp)
  for (k in seq_along(b)) {
    ok <- file.exists(tmp[k]) && file.size(tmp[k]) > 5000 &&
      any(grepl("o-policy-content", readLines(tmp[k], warn = FALSE)))
    if (ok) file.rename(tmp[k], cand$file[b[k]]) else unlink(tmp[k])
  }
  Sys.sleep(1)
}
missing <- sum(!file.exists(cand$file))
if (missing > 0) warning(missing, " pages could not be fetched; rerun to retry them")

# ---- 4. parse ----
clean <- function(x) {
  x <- gsub("\\s+", " ", gsub("<[^>]+>", " ", x))
  for (e in list(c("&#039;", "'"), c("&quot;", '"'), c("&amp;", "&"))) x <- gsub(e[1], e[2], x, fixed = TRUE)
  trimws(x)
}
tags <- function(html, name) {   # tag lists in the page body: Topics, Policy types, Sectors, ...
  m <- regmatches(html, regexpr(paste0('o-policy-content-list__title">', name, '</span>.*?</ul>'), html, perl = TRUE))
  if (!length(m)) return(character())
  clean(sub('^<span class="a-tag__label">(.*)</span>$', "\\1",
            regmatches(m, gregexpr('<span class="a-tag__label">.*?</span>', m, perl = TRUE))[[1]]))
}
aside <- function(html, name) {   # side panel fields: Country, Year, Status, ...
  m <- regmatches(html, regexpr(paste0('o-policy-aside-item__title">', name, '</span>.*?</li>'), html, perl = TRUE))
  if (!length(m)) return(NA_character_)
  v <- regmatches(m, regexpr('o-policy-aside-item__value">.*?</span>', m, perl = TRUE))
  if (!length(v)) NA_character_ else clean(sub('^o-policy-aside-item__value">', "", v))
}
rows <- list()
for (i in which(file.exists(cand$file))) {
  h <- paste(readLines(cand$file[i], warn = FALSE, encoding = "UTF-8"), collapse = " ")
  topics <- tags(h, "Topics")
  ctry <- aside(h, "Country"); if (is.na(ctry)) ctry <- aside(h, "Countries")
  countries <- if (is.na(ctry)) NA_character_ else trimws(strsplit(ctry, ",")[[1]])
  yr <- suppressWarnings(as.integer(aside(h, "Year")))
  title <- sub(" [-–] Policies.*$", "", clean(regmatches(h, regexpr("<title>.*?</title>", h, perl = TRUE))))
  iso <- cur_iso[[cand$policy_id[i]]]
  rows[[length(rows) + 1]] <- data.frame(
    country = if (length(countries)) countries else NA_character_,
    year = yr, policy_id = cand$policy_id[i], title = title,
    topics = paste(topics, collapse = "; "),
    electrification = "Electrification" %in% topics, energy_access = "Energy Access" %in% topics,
    archived_url = sub("id_/", "/", cand$archived_url[i]), current_iso3 = paste(iso, collapse = ";"))
}
wb <- do.call(rbind, rows)
# country names on the 2021 pages to iso3, through the current database's name list
nm <- unique(do.call(rbind, lapply(cur, function(p) do.call(rbind, lapply(p$countries, function(x)
  data.frame(country = x$name, iso3c = x$iso3))))))
nm <- nm %>% mutate(key = tolower(country)) %>% distinct(key, .keep_all = TRUE) %>% select(key, iso3c)
wb <- wb %>% mutate(key = tolower(country)) %>% left_join(nm, by = "key") %>%
  select(iso3c, country, year, policy_id, title, topics, electrification, energy_access, archived_url) %>%
  arrange(iso3c, year, policy_id)
write.csv(wb, file.path("Data", "raw", "iea_policies_wayback_2021.csv"), row.names = FALSE)
cat(n_distinct(wb$policy_id), "policies parsed;", sum(wb$electrification | wb$energy_access),
    "policy-country rows tagged Electrification or Energy Access;", sum(is.na(wb$iso3c)), "rows without iso3\n")
