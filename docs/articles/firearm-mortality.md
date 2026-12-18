# Firearm mortality after state law changes

Did states have lower firearm death rates after years in which
restrictive implementations outnumbered permissive ones? Across the 50
states and Washington, DC, the estimated difference was **−0.108 deaths
per 100,000**. The 95% confidence interval extended from −0.601 to
+0.385. These data allow for either lower or higher rates.

## Which deaths are counted?

The course package supplies `cdcfiremort` from [CDC/NCHS firearm
mortality
statistics](https://www.cdc.gov/nchs/state-stats/deaths/firearms.html).
The analysis uses the archived
[cdcfiremort.rda](https://github.com/Mint0o01/finalproject/blob/b9467eab75a0a96336e0293cfc93ad305a74c141/data/cdcfiremort.rda)
supplied in the [BST 260
template](https://github.com/vjcitn/bst260project-template). Each row
contains a jurisdiction, year, age-adjusted rate per 100,000, death
count and source URL. The age-adjusted rate combines firearm deaths
across intents, including suicide and homicide. Age adjustment improves
comparisons across populations with different age structures. Raw counts
describe the burden of deaths in each jurisdiction.

Code

``` r

library(finalproject)
library(ggplot2)
data("gunleg", package = "finalproject")
data("cdcfiremort", package = "finalproject")
fields <- c("YEAR", "Location", "Death.Rate", "Deaths.")
missing_n <- function(x) sum(is.na(x) | trimws(as.character(x)) == "")
missing <- vapply(cdcfiremort[fields], missing_n, numeric(1))
knitr::kable(data.frame(field = fields, missing = unname(missing)),
             col.names = c("CDC field", "Missing or blank"))
```

| CDC field  | Missing or blank |
|:-----------|-----------------:|
| YEAR       |                0 |
| Location   |                0 |
| Death.Rate |                0 |
| Deaths.    |                0 |

Code

``` r

stopifnot(nrow(cdcfiremort) == 612, all(missing == 0))
```

The 612 observations include an isolated year, 2005. Restricting the
analysis to consecutive years from 2014 through 2024 leaves 561
observations. Each observation links to the [policy
counts](https://mint0o01.github.io/finalproject/articles/gunleg.md) for
the preceding calendar year in the same jurisdiction.

Code

``` r

law <- policy_counts(gunleg)
panel <- link_mortality(law, cdcfiremort)
stopifnot(nrow(panel) == 561, length(unique(panel$state)) == 51,
          !anyDuplicated(panel[c("state", "year")]),
          all(panel$year == panel$law_year + 1),
          all(table(panel$year) == 51), all(table(panel$state) == 11),
          all(is.finite(panel$death_rate)), sum(panel$positive) == 96)
example <- subset(panel, abbr == "MA" & year %in% c(2016, 2019),
                  select = c(law_year, net, year, death_rate))
knitr::kable(example, row.names = FALSE, col.names = c("MA policy year", "Net", "Outcome year", "Rate"))
```

| MA policy year | Net | Outcome year | Rate |
|---------------:|----:|-------------:|-----:|
|           2015 |   2 |         2016 |  3.4 |
|           2018 |   2 |         2019 |  3.4 |

## How mortality changed

Code

``` r

annual <- do.call(rbind, lapply(split(panel, panel$year), function(z) {
  data.frame(year = z$year[1], deaths = sum(z$deaths),
             mean_rate = mean(z$death_rate),
             lower = unname(quantile(z$death_rate, 0.25)),
             upper = unname(quantile(z$death_rate, 0.75)))
}))
overview <- ggplot(annual, aes(year, mean_rate)) +
  geom_ribbon(aes(ymin = lower, ymax = upper), fill = "#CDE5EB") +
  geom_line(colour = "#155875", linewidth = 1) +
  geom_point(colour = "#155875", size = 2) +
  scale_x_continuous(breaks = seq(2014, 2024, 2)) +
  labs(x = NULL, y = "Age-adjusted deaths per 100,000",
       title = "Firearm mortality across 51 jurisdictions",
       subtitle = "The line shows the mean. Shading covers the middle 50% of rates.") +
  theme_minimal(base_size = 11)
overview
```

![The mean age-adjusted firearm mortality rate rose from 11.45 in 2014
to 16.52 in 2021 and fell to 14.61 by
2024.](firearm-mortality_files/figure-html/unnamed-chunk-3-1.png)

Code

``` r

knitr::kable(annual, digits = 2, row.names = FALSE,
             col.names = c("Year", "Total deaths", "Mean rate", "25th percentile",
                           "75th percentile"))
```

| Year | Total deaths | Mean rate | 25th percentile | 75th percentile |
|-----:|-------------:|----------:|----------------:|----------------:|
| 2014 |        33594 |     11.45 |            9.20 |           14.70 |
| 2015 |        36252 |     12.46 |            9.70 |           15.20 |
| 2016 |        38658 |     13.07 |           10.15 |           17.25 |
| 2017 |        39773 |     13.54 |           11.20 |           16.95 |
| 2018 |        39740 |     13.45 |           10.60 |           17.10 |
| 2019 |        39707 |     13.52 |           10.55 |           17.45 |
| 2020 |        45222 |     15.27 |           11.40 |           20.40 |
| 2021 |        48830 |     16.52 |           12.25 |           21.15 |
| 2022 |        48204 |     15.78 |           12.10 |           19.95 |
| 2023 |        46728 |     15.51 |           12.15 |           18.85 |
| 2024 |        44447 |     14.61 |           11.70 |           18.80 |

The mean rose from 11.45 deaths per 100,000 in 2014 to 16.52 in 2021. By
2024 it had fallen to 14.61, still 3.16 above the 2014 mean. Every
jurisdiction has the same weight, so the mean describes the average
jurisdiction. A national population rate would answer a different
question. The shaded band describes geographic variation.

## Trends by jurisdiction

In 2024, **48 of 51 jurisdictions** had higher rates than in 2014. The
largest increases were in New Mexico (+10.6 per 100,000) and Mississippi
(+9.7). Rates declined in New Jersey (−1.3), California (−0.4) and North
Dakota (−0.1). An endpoint comparison can hide a reversal. Mississippi
rose from 18.3 in 2014 to 33.9 in 2021, then fell to 28.0 in 2024.

The six figures use the same vertical scale. Each panel follows one
jurisdiction over eleven years. The two year labels mark the beginning
and end of the series.

Code

``` r

ids <- sort(unique(as.character(panel$abbr)))
groups <- split(ids, ceiling(seq_along(ids) / 9))
top <- max(35, ceiling(max(panel$death_rate) / 5) * 5)
for (codes in groups) {
  part <- panel[panel$abbr %in% codes, ]
  print(ggplot(part, aes(year, death_rate)) +
    geom_line(colour = "#155875", linewidth = 0.85) +
    facet_wrap(~abbr, ncol = 3, drop = TRUE) +
    scale_x_continuous(breaks = c(2014, 2024), expand = expansion(mult = 0.15)) +
    scale_y_continuous(breaks = c(0, 15, 30), limits = c(0, top)) +
    labs(x = NULL, y = "Age-adjusted deaths per 100,000") +
    theme_minimal(base_size = 10) +
    theme(strip.text = element_text(face = "bold"),
          panel.grid.minor = element_blank(),
          panel.spacing = grid::unit(1, "lines")))
}
```

![](firearm-mortality_files/figure-html/unnamed-chunk-4-1.png)

![](firearm-mortality_files/figure-html/unnamed-chunk-4-2.png)

![](firearm-mortality_files/figure-html/unnamed-chunk-4-3.png)

![](firearm-mortality_files/figure-html/unnamed-chunk-4-4.png)

![](firearm-mortality_files/figure-html/unnamed-chunk-4-5.png)

![](firearm-mortality_files/figure-html/unnamed-chunk-4-6.png)

## Two ways to measure a policy change

The
[proposal](https://mint0o01.github.io/finalproject/articles/proposal.md)
specifies a continuous measure. Subtracting permissive from restrictive
implementations gives a net count. The primary coefficient estimates the
difference in next year’s rate associated with a one-unit higher net
count. The binary comparison asks the question in the opening paragraph
directly. It compares 96 observations with a positive prior-year balance
against 465 with a zero or negative balance.

State fixed effects account for stable differences across jurisdictions.
Calendar-year fixed effects account for shifts common to all
jurisdictions. The regressions weight each jurisdiction-year equally.
Standard errors are clustered by jurisdiction to allow observations
within each jurisdiction to be correlated over time. The small-sample
adjustment counts all fixed effects.

The primary model uses the following R formula, with each row already
linked to the previous calendar year’s policy count.

``` r

fixest::feols(death_rate ~ net | state + year, data = panel,
              vcov = ~state, ssc = fixest::ssc(K.fixef = "full"))
```

The net count ranges from −2 to +7 and varies over time in 41
jurisdictions. Only 33 jurisdictions switch between a positive and a
nonpositive count. This distinction matters because each model uses a
different source of within-state variation.

Code

``` r

models <- estimate_models(panel)
extract <- function(name) {
  model <- models[[name]]
  ct <- fixest::coeftable(model)
  ci <- stats::confint(model, level = 0.95)
  data.frame(model = name, term = rownames(ct), estimate = ct[, 1],
             SE = ct[, 2], low = ci[, 1], high = ci[, 2],
             p = ct[, 4], row.names = NULL)
}
results <- do.call(rbind, lapply(names(models), extract))
stopifnot(all(vapply(models, stats::nobs, numeric(1)) == 561))
knitr::kable(results, digits = 4, row.names = FALSE,
             col.names = c("Model", "Term", "Estimate", "SE", "95% low", "95% high", "p"))
```

| Model    | Term        | Estimate |     SE | 95% low | 95% high |      p |
|:---------|:------------|---------:|-------:|--------:|---------:|-------:|
| primary  | net         |   0.0019 | 0.0605 | -0.1196 |   0.1234 | 0.9753 |
| separate | restrictive |   0.0030 | 0.0606 | -0.1188 |   0.1248 | 0.9608 |
| separate | permissive  |   0.0424 | 0.3316 | -0.6235 |   0.7084 | 0.8987 |
| binary   | positive    |  -0.1080 | 0.2457 | -0.6014 |   0.3855 | 0.6622 |
| classes  | checks      |   0.3102 | 0.1436 |  0.0218 |   0.5986 | 0.0355 |
| classes  | eligibility |   0.1122 | 0.1428 | -0.1747 |   0.3991 | 0.4360 |
| classes  | other_net   |  -0.2265 | 0.1199 | -0.4673 |   0.0143 | 0.0646 |

Code

``` r

est <- results[match(c("net", "positive", "restrictive", "permissive"), results$term), ]
labs_y <- c("Net count (+1)", "Positive vs. nonpositive",
            "Restrictive count (+1)", "Permissive count (+1)")
est$label <- factor(labs_y, levels = rev(labs_y))
ggplot(est, aes(estimate, label)) +
  geom_vline(xintercept = 0, linetype = 2, colour = "#626970") +
  geom_segment(aes(x = low, xend = high, yend = label),
               linewidth = 1.1, colour = "#357289") +
  geom_point(size = 3, colour = "#163F53") +
  labs(x = "Estimated difference in deaths per 100,000", y = NULL,
       title = "All four intervals include zero",
       subtitle = "Dots show estimates. Lines show 95% confidence intervals.") +
  theme_minimal(base_size = 11) +
  theme(panel.grid.major.y = element_blank(), panel.grid.minor = element_blank())
```

![The 95 percent confidence intervals for the net count, positive
balance, restrictive count and permissive count all include
zero.](firearm-mortality_files/figure-html/unnamed-chunk-6-1.png)

**Primary model.** A one-unit increase in the prior-year net count
corresponded to an estimated increase of 0.002 deaths per 100,000 (95%
CI −0.120 to 0.123, p = 0.975). The estimate is close to zero. Its
interval includes changes in both directions.

**Binary comparison.** The estimated difference for a positive balance
was −0.108 per 100,000 (p = 0.662). This comparison treats net counts of
one and five alike. The continuous model assumes a constant difference
per unit. Neither specification provides clear evidence of lower
mortality in the following year.

**Separate counts.** When both counts enter the model together, the
estimates are +0.003 for restrictive and +0.042 for permissive
implementations. Only 21 permissive records contribute to this measure.
The wide interval for that coefficient limits comparisons between
directions.

**Exploratory policy classes.** The class model separates the two most
frequent categories, background checks (41 records) and prohibited
possessors (64), from the remaining net count. Both categories contain
only restrictive implementations in this period. The background-check
estimate was +0.310 per 100,000 (95% CI 0.022 to 0.599, unadjusted p =
0.036). Several coefficients were examined without a multiple-testing
correction. States may also respond to rising mortality by changing
policy. This finding warrants follow-up and cannot establish that
background checks increased mortality.

## Why can rates rise while the estimated association is near zero?

The trend describes how mortality changed across all jurisdictions. The
regression asks whether a jurisdiction’s rate differed from its usual
level after accounting for changes shared by all jurisdictions. A rise
that occurred everywhere in 2021 would enter the year effect. It would
provide no evidence by itself about the policy coefficient.

## What remains uncertain?

A one-year lag gives laws taking effect in January and December the same
weight. Enforcement, longer delays, changes in firearm ownership and
local economic conditions could all affect the estimates. Most
jurisdiction-years had no new implementation. Combining deaths across
intents may conceal different patterns for suicide and homicide. These
results describe state-level associations and cannot identify an
individual’s risk or the causal effect of a specific law.

A follow-up analysis could compare changes before and after
implementation to check for rising mortality before a law took effect.
Separating suicide from homicide and comparing one-year with longer lags
would also clarify what the combined measure may conceal.
