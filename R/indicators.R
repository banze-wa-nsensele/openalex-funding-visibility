# Funding visibility indicators.

# Wilson 95% confidence interval for a proportion.
wilson_ci <- function(x, n, z = 1.96) {
  if (n == 0) return(c(NA_real_, NA_real_))
  p <- x / n
  centre <- (p + z^2 / (2 * n)) / (1 + z^2 / n)
  half   <- z * sqrt(p * (1 - p) / n + z^2 / (4 * n^2)) / (1 + z^2 / n)
  c(centre - half, centre + half)
}

# Share of works with at least one funder link, by any grouping variable(s).
visibility_rate <- function(works, by = "country") {
  works$funded <- works$n_funders > 0
  groups <- split(works, works[by], drop = TRUE)
  out <- lapply(groups, function(g) {
    ci <- wilson_ci(sum(g$funded), nrow(g))
    row <- g[1, by, drop = FALSE]
    row$n_works    <- nrow(g)
    row$n_funded   <- sum(g$funded)
    row$visibility <- round(mean(g$funded), 3)
    row$ci_low     <- round(ci[1], 3)
    row$ci_high    <- round(ci[2], 3)
    row
  })
  res <- do.call(rbind, out)
  rownames(res) <- NULL
  res[order(-res$visibility), ]
}

# Correct an observed count of funded works for incomplete funder links.
# link_completeness = share of works known to be funded (from an external
# funder database) that actually carry a funder link in OpenAlex.
adjusted_funded <- function(observed_funded, link_completeness) {
  if (any(link_completeness <= 0 | link_completeness > 1)) {
    stop("link_completeness must be in (0, 1]")
  }
  observed_funded / link_completeness
}
