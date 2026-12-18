# Link a policy year to the next calendar year of mortality

Link a policy year to the next calendar year of mortality

## Usage

``` r
link_mortality(policies, mortality)
```

## Arguments

- policies:

  Output from policy_counts().

- mortality:

  The CDC data frame supplied as cdcfiremort.

## Value

A complete 561-row panel. Missing or duplicate keys stop the join.
