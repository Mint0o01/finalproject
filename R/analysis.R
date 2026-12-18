#' Count policy events by jurisdiction and effective year
#'
#' Counts implementation records separately from modifications and repeals.
#' Zero denotes no matching event recorded in this extract.
#' @param laws The RAND data frame supplied as gunleg.
#' @return A data frame with one row for each jurisdiction and policy year.
#' @export
policy_counts <- function(laws) {
  states <- sort(c(datasets::state.name, "District of Columbia"))
  years <- 2013:2023
  keys <- c("State","Law.ID","Effective.Date.Year","Effect","Type.of.Change","Law.Class")
  clean <- function(x) !anyNA(x) && all(nzchar(trimws(as.character(x))))
  stopifnot(all(vapply(laws[keys], clean, logical(1))),
            setequal(laws$State, states), all(years %in% laws$Effective.Date.Year))
  x <- laws[laws$Effective.Date.Year %in% years, ]
  stopifnot(!anyDuplicated(x$Law.ID), all(x$Effect %in% c("Restrictive","Permissive")),
            all(x$Type.of.Change %in% c("Implement","Modify","Repeal")))
  out <- expand.grid(state=states, law_year=years, stringsAsFactors=FALSE)
  count <- function(keep) {
    as.integer(table(factor(x$State[keep], levels=states),
                     factor(x$Effective.Date.Year[keep], levels=years)))
  }
  new <- x$Type.of.Change == "Implement"
  strict <- x$Effect == "Restrictive"
  out$restrictive <- count(new & strict)
  out$permissive <- count(new & !strict)
  out$modify <- count(x$Type.of.Change == "Modify")
  out$repeal <- count(x$Type.of.Change == "Repeal")
  out$net <- out$restrictive - out$permissive
  out$positive <- as.integer(out$net > 0)
  # The two largest implementation classes in this extract are restrictive.
  check <- x$Law.Class == "background checks"
  elig <- x$Law.Class == "prohibited possessor"
  stopifnot(all(strict[new & (check | elig)]))
  out$checks <- count(new & check)
  out$eligibility <- count(new & elig)
  out$other_net <- out$net - out$checks - out$eligibility
  codes <- c(stats::setNames(datasets::state.abb, datasets::state.name),
             "District of Columbia"="DC")
  out$abbr <- unname(codes[out$state])
  stopifnot(sum(out$restrictive + out$permissive) == sum(new))
  out
}

#' Link a policy year to the next calendar year of mortality
#'
#' @param policies Output from policy_counts().
#' @param mortality The CDC data frame supplied as cdcfiremort.
#' @return A complete 561-row panel. Missing or duplicate keys stop the join.
#' @export
link_mortality <- function(policies, mortality) {
  m <- mortality[mortality$YEAR %in% 2014:2024, ]
  rates <- data.frame(state=m$Location, year=m$YEAR,
                      death_rate=m$Death.Rate, deaths=m$Deaths.)
  policies$year <- policies$law_year + 1L
  key <- c("state","year")
  stopifnot(!anyDuplicated(rates[key]), !anyDuplicated(policies[key]))
  panel <- merge(rates, policies, by=key, all=TRUE)
  stopifnot(nrow(panel)==561L, all(stats::complete.cases(panel)),
            all(panel$year==panel$law_year+1L), all(is.finite(panel$death_rate)),
            all(table(panel$state, panel$year)==1L))
  panel
}

#' Fit the primary model and three sensitivity specifications
#'
#' @param panel Output from link_mortality().
#' @return A named list of four fixest models with state-clustered inference.
#' @export
estimate_models <- function(panel) {
  fit <- function(formula) {
    model <- fixest::feols(formula, data=panel, vcov=~state,
                           ssc=fixest::ssc(K.fixef="full"), nthreads=1)
    stopifnot(stats::nobs(model)==nrow(panel))
    model
  }
  list(primary=fit(death_rate ~ net | state + year),
       separate=fit(death_rate ~ restrictive + permissive | state + year),
       binary=fit(death_rate ~ positive | state + year),
       classes=fit(death_rate ~ checks + eligibility + other_net | state + year))
}
