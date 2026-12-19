# Offline tests: Rscript tests/test_indicators.R (from the project folder)
source("R/fetch.R")
source("R/indicators.R")

# Wilson interval brackets the observed proportion
ci <- wilson_ci(30, 100)
stopifnot(ci[1] < 0.30, ci[2] > 0.30, ci[1] > 0, ci[2] < 1)

# Funder links are counted from either field
stopifnot(n_funder_links(list(funders = list(1, 2))) == 2)
stopifnot(n_funder_links(list(grants = list(1))) == 1)
stopifnot(n_funder_links(list(funders = list(1, 2), awards = list(1))) == 2)
stopifnot(n_funder_links(list(awards = list(1, 2, 3))) == 3)
stopifnot(n_funder_links(list()) == 0)

# Parsing and indicator on the fixture
w <- oa_from_file("tests/fixture_works.json", "XX")
stopifnot(nrow(w) == 30, all(c("id", "year", "language", "n_funders") %in% names(w)))
v <- visibility_rate(w, "language")
stopifnot(all(v$visibility >= 0 & v$visibility <= 1), sum(v$n_works) == 30)

# Adjustment
stopifnot(adjusted_funded(50, 0.5) == 100)
stopifnot(inherits(try(adjusted_funded(50, 0), silent = TRUE), "try-error"))

cat("All tests passed\n")
