# OpenAlex funding visibility

Measures how visible health research funding is in OpenAlex: the share of health-science works, by country and language, that carry at least one funder link. This is the first building block of a framework that separates real funding gaps from gaps in funding metadata, with a focus on sub-Saharan and francophone Africa.

Author: Banze Wa Nsensele (PhD candidate, Global Health and Health Systems, EUCLID University). ORCID: https://orcid.org/0009-0003-3737-8330

## What it does

1. Draws a reproducible random sample of works per country from the OpenAlex API (health sciences domain, chosen years).
2. Counts funder links on each work (current `funders` and `awards` fields; the retired `grants` field is still read in older saved responses).
3. Computes the **funding visibility rate** with Wilson 95% confidence intervals, by country and by language of publication.
4. Provides a simple correction of funded-work counts for incomplete links, using a completeness rate estimated from an external funder database.

## Run

Requires R with the `httr` and `jsonlite` packages.

```
Rscript tests/test_indicators.R   # offline tests
Rscript run.R offline             # pipeline on the synthetic test fixture
OPENALEX_MAILTO=you@example.org Rscript run.R   # live run on OpenAlex
```

Outputs go to `output/`: the sampled works, visibility tables by country and language, and a chart.

Countries, years, sample size and the OpenAlex domain are set at the top of `run.R`.

## Status and limits

- Early version: tested offline on a synthetic fixture (`tests/fixture_works.json`, not real data). Filters and fields checked against the live OpenAlex API on 19 December 2026 (the API now exposes `funders` and `awards`; requesting the retired `grants` field returns an error).
- Funder links measure visibility, not funding amounts.
- Planned next: topic and disease mapping, validation against public funder databases, adjusted inequality measures.

## Licence

MIT (see LICENSE).
