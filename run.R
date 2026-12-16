# Pipeline: sample works per country, compute funding visibility,
# write a table and a chart. Run from the project folder:
#   Rscript run.R          (live, needs internet)
#   Rscript run.R offline  (uses the test fixture)

source("R/fetch.R")
source("R/indicators.R")

args    <- commandArgs(trailingOnly = TRUE)
offline <- length(args) > 0 && args[1] == "offline"

# Francophone sub-Saharan countries plus comparators (edit freely).
countries <- c("CD", "SN", "CI", "CM", "BF", "NG", "KE", "ZA")
years     <- 2018:2024
n_per     <- 200
mailto    <- Sys.getenv("OPENALEX_MAILTO", unset = NA)

if (offline) {
  works <- oa_from_file("tests/fixture_works.json", "XX")
  works$country <- rep(c("CD", "SN", "KE"), length.out = nrow(works))
} else {
  works <- do.call(rbind, lapply(countries, function(cc) {
    message("Fetching ", cc)
    Sys.sleep(0.2)
    oa_sample(cc, years, n = n_per,
              mailto = if (is.na(mailto)) NULL else mailto)
  }))
}

by_country  <- visibility_rate(works, "country")
works$lang  <- ifelse(works$language %in% c("fr", "en"), works$language, "other")
by_language <- visibility_rate(works, "lang")

dir.create("output", showWarnings = FALSE)
write.csv(works,       "output/works_sample.csv",           row.names = FALSE)
write.csv(by_country,  "output/visibility_by_country.csv",  row.names = FALSE)
write.csv(by_language, "output/visibility_by_language.csv", row.names = FALSE)

png("output/visibility_by_country.png", width = 900, height = 520, res = 110)
par(mar = c(4, 5, 3, 1))
o <- by_country[order(by_country$visibility), ]
plot(o$visibility, seq_len(nrow(o)), xlim = c(0, 1), pch = 19, yaxt = "n",
     xlab = "Share of health works with a funder link", ylab = "",
     main = "Funding visibility in OpenAlex, health sciences")
segments(o$ci_low, seq_len(nrow(o)), o$ci_high, seq_len(nrow(o)))
axis(2, at = seq_len(nrow(o)), labels = o$country, las = 1)
dev.off()

print(by_country)
print(by_language)
