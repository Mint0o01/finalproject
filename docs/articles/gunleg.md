# When did states implement firearm laws?

How often did states implement restrictive and permissive firearm
provisions between 2013 and 2023? The distinction matters because
changes to existing provisions also appear in the database. Counting
every row would give 333 changes. Counting only implementations gives
**225**, including 204 restrictive and 21 permissive records.

## What the records measure

The course package supplies `gunleg` from [RAND’s State Firearm Law
Database](https://www.rand.org/pubs/tools/TLA243-2-v4.html). The
analysis uses the copy of
[gunleg.rda](https://github.com/Mint0o01/finalproject/blob/b9467eab75a0a96336e0293cfc93ad305a74c141/data/gunleg.rda)
supplied in the [BST 260
template](https://github.com/vjcitn/bst260project-template). It contains
23 fields and effective years ranging from 1813 to 2025. The unit here
is a coded record. Several provisions can belong to one statute. The
effective year assigns a record to a calendar year, the change type
identifies the action, and the effect gives the direction of the policy
change.

Code

``` r

library(finalproject)
library(ggplot2)
data("gunleg", package = "finalproject")
missing_n <- function(x) sum(is.na(x) | trimws(as.character(x)) == "")
fields <- c("State", "Law.ID", "Effective.Date.Year", "Effect",
            "Type.of.Change", "Law.Class", "Supersession.Date.Year",
            "Age.for.Minimum.Age.Laws", "Statutory.Citation")
stopifnot(all(fields %in% names(gunleg)))
audit <- data.frame(field = fields,
                    missing = unname(vapply(gunleg[fields], missing_n, numeric(1))))
audit$percent <- round(100 * audit$missing / nrow(gunleg), 1)
knitr::kable(audit, col.names = c("Field", "Missing or blank", "Percent"))
```

| Field                    | Missing or blank | Percent |
|:-------------------------|-----------------:|--------:|
| State                    |                0 |     0.0 |
| Law.ID                   |                0 |     0.0 |
| Effective.Date.Year      |                0 |     0.0 |
| Effect                   |                0 |     0.0 |
| Type.of.Change           |                0 |     0.0 |
| Law.Class                |                0 |     0.0 |
| Supersession.Date.Year   |             1329 |    69.9 |
| Age.for.Minimum.Age.Laws |             1528 |    80.3 |
| Statutory.Citation       |               50 |     2.6 |

All 1,902 records have an effective year and the fields needed for
classification. The supersession year is empty in 1,329 records. A blank
can occur when no replacement has been recorded. Minimum age is blank in
1,528 records, including provisions to which an age limit may not apply.
Missing statutory citations in 50 records limit the ability to check the
coding against the underlying text. Dropping every incomplete row would
discard records that have the information needed to count
implementations.

## Annual changes

The study starts in 2013 because the [mortality
analysis](https://mint0o01.github.io/finalproject/articles/firearm-mortality.md)
pairs each policy year with the following year’s deaths. Each
jurisdiction contributes one row per year, including years with no
recorded implementation. Modifications and repeals remain separate.

Code

``` r

law <- policy_counts(gunleg)
annual <- aggregate(cbind(restrictive, permissive, modify, repeal, net) ~ law_year,
                    data = law, FUN = sum)
stopifnot(nrow(law) == 561, !anyDuplicated(law[c("state", "law_year")]),
          sum(law$restrictive) == 204, sum(law$permissive) == 21,
          sum(law$modify) == 97, sum(law$repeal) == 11)
knitr::kable(annual, col.names = c("Year", "Restrictive", "Permissive",
                                  "Modified", "Repealed", "Net"))
```

| Year | Restrictive | Permissive | Modified | Repealed | Net |
|-----:|------------:|-----------:|---------:|---------:|----:|
| 2013 |          36 |          2 |       17 |        0 |  34 |
| 2014 |          19 |          2 |        6 |        1 |  17 |
| 2015 |          16 |          2 |        6 |        3 |  14 |
| 2016 |          11 |          1 |        6 |        1 |  10 |
| 2017 |           5 |          6 |        6 |        0 |  -1 |
| 2018 |          33 |          3 |        9 |        0 |  30 |
| 2019 |          28 |          1 |        6 |        0 |  27 |
| 2020 |          16 |          1 |        6 |        0 |  15 |
| 2021 |          11 |          2 |        8 |        1 |   9 |
| 2022 |          16 |          0 |       17 |        0 |  16 |
| 2023 |          13 |          1 |       10 |        5 |  12 |

Code

``` r

trend <- rbind(data.frame(year = annual$law_year, count = annual$restrictive,
                          direction = "Restrictive"),
               data.frame(year = annual$law_year, count = annual$permissive,
                          direction = "Permissive"))
ggplot(trend, aes(year, count, colour = direction, shape = direction)) +
  geom_line(linewidth = 0.9) + geom_point(size = 2.3) +
  scale_colour_manual(values = c(Restrictive = "#155875", Permissive = "#B64D1D")) +
  scale_x_continuous(breaks = seq(2013, 2023, 2)) +
  expand_limits(y = 0) +
  labs(x = "Effective year", y = "Implementation records", colour = NULL, shape = NULL) +
  theme_minimal(base_size = 11) + theme(legend.position = "top")
```

![Restrictive implementations outnumbered permissive ones in every study
year except 2017.](gunleg_files/figure-html/unnamed-chunk-3-1.png)

Restrictive implementations fell from 36 in 2013 to 5 in 2017, then rose
to 33 in 2018. Only in 2017 did permissive implementations outnumber
restrictive ones, by 6 to 5. The annual totals hide where those changes
occurred.

## Which states accounted for those changes?

Code

``` r

law$balance <- with(law, ifelse(restrictive + permissive == 0, "None",
                      ifelse(net > 0, "More restrictive",
                      ifelse(net < 0, "More permissive", "Equal counts"))))
ids <- sort(unique(as.character(law$abbr)))
law$group <- factor(ceiling(match(law$abbr, ids) / 17))
law$code <- factor(law$abbr, levels = rev(ids))
ggplot(law, aes(law_year, code, fill = balance)) +
  geom_tile(colour = "white", linewidth = 0.32) +
  facet_wrap(~group, nrow = 1, scales = "free_y") +
  scale_x_continuous(breaks = c(2013, 2018, 2023)) +
  scale_fill_manual(values = c("More restrictive" = "#155875",
                               "More permissive" = "#C35623",
                               "Equal counts" = "#9573A3", "None" = "#E6ECF0")) +
  labs(x = "Effective year", y = NULL, fill = NULL) +
  guides(fill = guide_legend(nrow = 2)) +
  theme_minimal(base_size = 10) +
  theme(legend.position = "bottom", panel.grid = element_blank(),
        strip.text = element_blank())
```

![State-by-year tiles show where restrictive or permissive records
predominated. Gray tiles mark no recorded
implementation.](gunleg_files/figure-html/unnamed-chunk-4-1.png)

California had the highest count of restrictive implementation records
(17), followed by New York and Washington (16 each). Together these
three states accounted for 49 of 204 restrictive implementations, or
24%. The largest permissive count was two, a total reached by Arkansas,
Idaho, Tennessee and Texas. The colors show which direction predominated
in each year, so a single blue square may represent several changes.

Of 561 jurisdiction-years, 447 had no recorded implementation, 96 had a
positive net count and 18 had a negative count. A year without an
implementation can still have many laws in force. The net count measures
new activity and gives every record equal weight.

Code

``` r

ma <- subset(law, abbr == "MA" & law_year %in% c(2015, 2018),
             select = c(law_year, restrictive, permissive, net))
knitr::kable(ma, row.names = FALSE, col.names = c("Massachusetts", "Restrictive", "Permissive", "Net"))
```

| Massachusetts | Restrictive | Permissive | Net |
|--------------:|------------:|-----------:|----:|
|          2015 |           3 |          1 |   2 |
|          2018 |           2 |          0 |   2 |

Massachusetts illustrates what the summary loses. Three restrictive and
one permissive implementation in 2015 yield the same net count as two
restrictive and no permissive implementations in 2018. The next analysis
therefore also estimates separate coefficients for the two directions.

## What can these counts tell us?

The direction of recorded changes varied across states and years. These
counts capture neither the scope of a provision nor how consistently it
was enforced. A useful next step would be to review the statutory
citations for years with several changes, identify provisions enacted
together and check whether counting each statute once alters the trend.
