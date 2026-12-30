#' Choose one Urban FIA or FIA evaluation for each population
#'
#' @description
#' Picks the latest evaluation for each population, or the one closest to a year you choose, such as a Census year. `ufia_select_evals()` is for Urban FIA, where a population is a city or a state's urban areas. `fia_select_evals()` is for standard FIA, where it is usually a state.
#'
#' `acs_midyear()` gives the middle year of an American Community Survey (ACS) 5-year release, which is a reasonable year to match.
#'
#' @param type the type of evaluation, see Details
#' @param populations the populations to keep, such as `'Baltimore, Maryland Urban Area'`. By default, all of them. The names are in the POPULATION_NAME column of [ufia_evals()] and [fia_evals()].
#' @param states the states to keep, as abbreviations (`c('MD', 'VA')`) or FIPS codes (24). By default, every state in the folder, which is slow when there are many.
#' @param which `'latest'` for the most recent report year, or `'closest'` for the one nearest to `target_year`. When two are equally close, the later one is used.
#' @param target_year the year to match when `which = 'closest'`
#' @param match_on what to compare with `target_year`: `'report_year'`, or `'meas_year'` for the median year the plots were measured, which is often closer to when the data describe
#' @param end_year the last year of an ACS 5-year release, such as 2023 for 2019-2023
#' @inheritParams fia_read
#'
#' @return a tibble with one row per population: its evaluation, report year, and the years its plots were measured. Give it to [ufia_plots()] or [fia_plots()]. `acs_midyear()` returns a year.
#' @order 2
#' @export
#'
#' @details
#' The types for Urban FIA are:
#' * `'Curr'`: trees and area
#' * `'FS'`: trees and area, using only plots that were fully sampled
#' * `'All'`: total area and the sample response rate
#' * `'Invs'`: invasive species
#'
#' The types for standard FIA include:
#' * `'EXPVOL'`: number of trees, volume, biomass, and carbon
#' * `'EXPCURR'`: area
#' * `'EXPALL'`: all plots, including those not sampled
#' * `'EXPGROW'`, `'EXPMORT'`, `'EXPREMV'`: growth, mortality, and removals
#'
#' Texas has two standard FIA populations, "Texas" and "Texas(East)", which overlap. Keep one of them.
#'
#' @references
#' Urban FIADB user guide v13.0, sections 4.10.1 (EVALID) and 4.10.3 (REPORT_YEAR). FIADB user guide v9.4, sections 9.2 (POP_EVAL), 9.5 (POP_EVAL_TYP), and 11.2 (REF_POP_EVAL_TYP_DESCR).
#'
#' @inheritSection fia_get FIA user guides
#' @seealso [ufia_evals()] and [fia_evals()] to list every evaluation, and [ufia_plots()] and [fia_plots()] for the next step
#' @examples
#' # the middle of the 2019-2023 ACS
#' acs_midyear(2023)
#'
#' \dontrun{
#' # Baltimore, for the evaluation closest to the 2019-2023 ACS
#' ufia_select_evals(
#'     'Curr'
#'   , populations = 'Baltimore, Maryland Urban Area'
#'   , which = 'closest'
#'   , target_year = acs_midyear(2023)
#' )
#'
#' # the latest evaluation for trees in Maryland
#' fia_select_evals('EXPVOL', states = 'MD')
#' }
fia_select_evals <- function(
    type = 'EXPVOL'
  , populations = NULL
  , states = NULL
  , which = c('latest', 'closest')
  , target_year = NULL
  , match_on = c('report_year', 'meas_year')
  , dir = getOption('fia.dir', 'FIADB_CSV')
) {
  which <- match.arg(which)
  match_on <- match.arg(match_on)
  check_target_year(which, target_year)

  evals <- fia_evals(states, dir) |>
    filter(EVAL_TYPE == type) |>
    keep_populations(populations)
  if (nrow(evals) == 0) {
    cli::cli_abort(c(
        "There are no evaluations of type {.val {type}}."
      , "i" = "See the EVAL_TYPE column of {.fn fia_evals}."
    ))
  }

  evals |>
    left_join(fia_eval_meas_year(evals$EVALID, dir), by = 'EVALID') |>
    choose_evals(which, target_year, match_on)
}

#' @rdname fia_select_evals
#' @order 1
#' @export
ufia_select_evals <- function(
    type = c('Curr', 'FS', 'All', 'Invs')
  , populations = NULL
  , which = c('latest', 'closest')
  , target_year = NULL
  , match_on = c('report_year', 'meas_year')
  , dir = getOption('ufia.dir', 'FIADB_URBAN_ENTIRE_CSV')
) {
  type <- match.arg(type)
  which <- match.arg(which)
  match_on <- match.arg(match_on)
  check_target_year(which, target_year)

  evals <- ufia_evals(dir) |>
    filter(EVAL_TYPE == type) |>
    keep_populations(populations)

  evals |>
    left_join(ufia_eval_meas_year(evals$EVALID, dir), by = 'EVALID') |>
    choose_evals(which, target_year, match_on)
}

#' @rdname fia_select_evals
#' @order 3
#' @export
acs_midyear <- function(end_year) end_year - 2

check_target_year <- function(which, target_year, call = rlang::caller_env()) {
  if (which == 'closest' && is.null(target_year)) {
    cli::cli_abort(
        "{.code which = 'closest'} needs a {.arg target_year}, such as 2020 or {.code acs_midyear(2023)}."
      , call = call
    )
  }
}

# a misspelled population is an error, instead of quietly returning nothing
keep_populations <- function(evals, populations, call = rlang::caller_env()) {
  if (is.null(populations)) return(evals)
  unknown <- setdiff(populations, evals$POPULATION_NAME)
  if (length(unknown) > 0) {
    cli::cli_abort(c(
        "Cannot find {cli::qty(unknown)}population{?s} {.val {unknown}} for this type of evaluation."
      , "i" = "See the POPULATION_NAME column of {.fn ufia_evals} or {.fn fia_evals}."
    ), call = call)
  }
  filter(evals, POPULATION_NAME %in% populations)
}

# one evaluation per population
choose_evals <- function(evals, which, target_year, match_on) {
  if (which == 'latest') {
    evals <- slice_max(evals, REPORT_YEAR, n = 1, with_ties = FALSE, by = POPULATION_NAME)
  } else {
    year <- if (match_on == 'report_year') evals$REPORT_YEAR else evals$MEAS_YEAR_MEDIAN
    evals <- evals |>
      mutate(YEAR_GAP = abs(year - target_year)) |>
      arrange(POPULATION_NAME, YEAR_GAP, desc(REPORT_YEAR)) |>
      slice_head(n = 1, by = POPULATION_NAME)
  }
  arrange(evals, POPULATION_NAME)
}
