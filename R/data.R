#' data from CDC on homicide rates by state by year
#' @note This data frame describes murder rates over time in the 50 states and D.C. 
#' The dataset is available at [https://www.cdc.gov/nchs/state-stats/deaths/homicide.html](https://www.cdc.gov/nchs/state-stats/deaths/homicide.html).  
#' @format data.frame
#' @docType data
"cdcmurd"

#' Age-adjusted firearm mortality by jurisdiction and year
#'
#' CDC/NCHS firearm mortality across all intents. Each observation reports
#' a rate per 100,000 residents and the corresponding death count.
#' @format A data frame with 612 rows and five columns: YEAR, Location,
#'   Death.Rate, Deaths. and URL. Covers 2005 and 2014 to 2024.
#' @source [CDC/NCHS](https://www.cdc.gov/nchs/state-stats/deaths/firearms.html)
#' @docType data
"cdcfiremort"

#' RAND state firearm policy records
#'
#' A single statute can generate multiple implementation records.
#' @format A data frame with 1,902 rows and 23 fields. The analyses use
#'   State, Law.ID, Law.Class, Effect, Type.of.Change and Effective.Date.Year.
#' @source [RAND State Firearm Law Database](https://www.rand.org/pubs/tools/TLA243-2-v4.html)
#' @docType data
"gunleg"

#' data from CDC on waterborne and foodborne illness events
#' @note The source is `https://data.cdc.gov/api/v3/views/5xkq-dg7x/query.json`
#' Run the example to see metadata labels.
#' @examples
#' data("waterborne", package="finalproject")
#' unique(unlist(lapply(waterborne, names)))
#' waterborne[[1]]
"waterborne"
