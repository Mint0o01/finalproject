library(finalproject)
data(gunleg)
data(cdcfiremort)
data(waterborne)
stopifnot(length(waterborne)>0)
law <- policy_counts(gunleg)
panel <- link_mortality(law, cdcfiremort)
stopifnot(sum(law$restrictive)==204, sum(law$permissive)==21,
          sum(law$modify)==97, sum(law$repeal)==11, sum(law$positive)==96,
          nrow(panel)==561, length(unique(panel$state))==51)
stopifnot(inherits(try(link_mortality(law, cdcfiremort[-1,]),silent=TRUE),"try-error"),
          inherits(try(link_mortality(law, rbind(cdcfiremort,cdcfiremort[1,])),silent=TRUE),"try-error"))
mods <- estimate_models(panel)
center <- function(v) v-ave(v,panel$state)-ave(v,panel$year)+mean(v)
x <- center(panel$net)
y <- center(panel$death_rate)
b <- sum(x*y)/sum(x*x)
se <- sqrt(sum(tapply(x*(y-b*x),panel$state,sum)^2)*51/50*560/499)/sum(x*x)
stopifnot(abs(coef(mods$primary)[1]-b)<1e-9,
          abs(sqrt(vcov(mods$primary)[1,1])-se)<1e-9)

# Check each exposure, all four model formulas and the descriptive results.
stopifnot(all(panel$law_year + 1L == panel$year),
          nrow(panel) == length(unique(panel$state)) * length(unique(panel$year)),
          sum(panel$checks) == 41, sum(panel$eligibility) == 64,
          all(panel$net == panel$checks + panel$eligibility + panel$other_net),
          sum(panel$net < 0) == 18, sum(panel$net == 0) == 447,
          sum(panel$restrictive + panel$permissive == 0) == 447,
          all(panel$positive == as.integer(panel$net > 0L)))
vary <- function(x) sum(tapply(x, panel$state, function(y) length(unique(y)) > 1L))
stopifnot(vary(panel$net) == 41, vary(panel$positive) == 33)
rates <- with(panel, tapply(death_rate, list(abbr, year), identity))
change <- round(rates[, "2024"] - rates[, "2014"], 1)
stopifnot(sum(change > 0) == 48, change["NM"] == 10.6, change["MS"] == 9.7,
          setequal(names(change[change < 0]), c("CA","NJ","ND")))
# Independent check with explicit indicator variables.
for (name in names(mods)) {
  fit <- mods[[name]]
  terms <- names(coef(fit))
  f <- reformulate(c(terms, "factor(state)", "factor(year)"), "death_rate")
  ref <- lm(f, data = panel)
  stopifnot(nobs(fit) == 561, max(abs(coef(fit) - coef(ref)[terms])) < 1e-8)
}
