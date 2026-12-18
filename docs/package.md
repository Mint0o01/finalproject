# finalproject

## State firearm laws and firearm mortality, 2014–2024

**Yumin Min · Harvard BST 260 · Fall 2026**

Were firearm death rates lower in years following more restrictive than
permissive policy changes? Across the 50 states and Washington, DC, the
estimated difference was **−0.108 deaths per 100,000** (95% CI −0.601 to
+0.385). The interval includes both lower and higher rates.

The primary model asks how much the rate differed for each additional
restrictive implementation relative to permissive ones. The estimate was
+0.002 per 100,000 (95% CI −0.120 to +0.123). Both comparisons account
for stable differences between states and shifts shared across years.
Neither establishes causality.

![The mean age-adjusted firearm death rate across the 51 jurisdictions
rose through 2021 and declined through
2024.](reference/figures/mortality.png)

The mean age-adjusted firearm death rate across the 51 jurisdictions
rose through 2021 and declined through 2024.

## Explore the evidence

[Open Policy Atlas](https://mint0o01.github.io/finalproject/) to map
mortality and law changes, compare two jurisdictions and inspect the
model estimates.

1.  [When did states implement firearm
    laws?](https://mint0o01.github.io/finalproject/articles/gunleg.html)
    See why only 225 of 333 changes enter the exposure and where those
    changes occurred.
2.  [Firearm mortality after state law
    changes](https://mint0o01.github.io/finalproject/articles/firearm-mortality.html)
    Explore all 51 time series, the one-year lag and the uncertainty
    around each estimate.

The
[proposal](https://mint0o01.github.io/finalproject/articles/proposal.html)
describes the questions and planned analysis. The [function
reference](https://mint0o01.github.io/finalproject/reference/index.html)
documents the datasets and analysis functions.

## Reproduce the analysis

The [source repository](https://github.com/Mint0o01/finalproject) builds
on Vincent Carey’s [BST 260
template](https://github.com/vjcitn/bst260project-template). The RAND
and CDC data are bundled with the R package. No live data download is
needed.

Use R 4.5 or later and the [Quarto command-line
tool](https://quarto.org/docs/get-started/). Install any missing
dependencies from the R console. The analysis uses fixest 0.14.2 or
later.

``` r

install.packages(c("fixest", "ggplot2", "quarto", "rmarkdown", "knitr", "pkgdown", "jsonlite"))
```

From the project root, run the following command in a terminal. It
installs the local package in a temporary library, checks the data and
estimates, regenerates the figure and builds the site with
[`pkgdown::build_site()`](https://pkgdown.r-lib.org/reference/build_site.html).
Open `docs/index.html` to read the results.

``` sh
Rscript tools/reproduce.R
```

The interactive homepage is a self-contained snapshot in
`tools/policy-atlas.html`. The build checks all six series against the R
panel and retains the generated package homepage at `docs/package.html`.
If you change a dataset, model or article, update the snapshot and
review the data checks before rebuilding.

To install the version currently on GitHub and check the course dataset
in R, use the following commands with devtools installed.

``` r

devtools::install_github("Mint0o01/finalproject")
data("waterborne", package = "finalproject")
stopifnot(length(waterborne) > 0)
```

## AI assistance

I used ChatGPT to assist with analysis planning, R programming, data
validation, statistical interpretation, and the development of
interactive visualizations. ChatGPT also assisted with drafting and
revising the written report and website. See the [proposal
review](https://mint0o01.github.io/finalproject/articles/proposal.html#ai-assisted-review)
for the review prompt.
