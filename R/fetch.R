# Fetch a random sample of OpenAlex works and keep the fields needed
# to measure funding visibility (country, year, language, funder links).

library(httr)
library(jsonlite)

OA_BASE <- "https://api.openalex.org/works"

# Build the OpenAlex filter string from simple arguments.
oa_filter <- function(country, years, domain_id = 4) {
  paste0(
    "institutions.country_code:", country,
    ",publication_year:", min(years), "-", max(years),
    ",primary_topic.domain.id:", domain_id
  )
}

# Number of funder links on one work. Uses the current "funders" and
# "awards" fields, and still reads the retired "grants" field in older saved
# responses, so the code survives OpenAlex schema changes.
n_funder_links <- function(work) {
  n_of <- function(x) if (is.null(x)) 0 else length(x)
  max(n_of(work$funders), n_of(work$awards), n_of(work$grants))
}

# Turn a parsed OpenAlex "results" list into a data frame.
parse_works <- function(results, country) {
  if (length(results) == 0) return(data.frame())
  data.frame(
    id        = vapply(results, function(w) w$id, character(1)),
    year      = vapply(results, function(w) as.integer(w$publication_year), integer(1)),
    language  = vapply(results, function(w) if (is.null(w$language)) NA_character_ else w$language, character(1)),
    n_funders = vapply(results, n_funder_links, numeric(1)),
    country   = country,
    stringsAsFactors = FALSE
  )
}

# Draw a reproducible random sample of works for one country.
# mailto puts the request in OpenAlex's polite pool; api_key is optional.
oa_sample <- function(country, years, n = 200, seed = 2027,
                      domain_id = 4, mailto = NULL, api_key = NULL) {
  query <- list(
    filter   = oa_filter(country, years, domain_id),
    sample   = n,
    seed     = seed,
    `per-page` = min(n, 200),
    select   = "id,publication_year,language,funders,awards"
  )
  if (!is.null(mailto))  query$mailto  <- mailto
  if (!is.null(api_key)) query$api_key <- api_key
  resp <- GET(OA_BASE, query = query, timeout(60))
  stop_for_status(resp)
  body <- fromJSON(content(resp, "text", encoding = "UTF-8"), simplifyVector = FALSE)
  parse_works(body$results, country)
}

# Read a saved OpenAlex response (used for offline tests).
oa_from_file <- function(path, country) {
  body <- fromJSON(path, simplifyVector = FALSE)
  parse_works(body$results, country)
}
