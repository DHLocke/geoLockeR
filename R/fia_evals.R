#' List Urban FIA and FIA evaluations
#'
#' @description
#' An evaluation (EVALID) is a group of plots that represents one population, for one report year and one kind of estimate. A plot belongs to many evaluations, so estimates must use one at a time or plots are counted more than once.
#'
#' `ufia_evals()` and `fia_evals()` list every evaluation. `ufia_eval_meas_year()` and `fia_eval_meas_year()` give the years the plots in each one were measured, because a report year summarizes several earlier years of field work.
#'
#' @param evalids the EVALIDs to look up. By default, `ufia_eval_meas_year()` looks up all of them.
#' @inheritParams fia_read
#'
#' @return
#' The evals functions return a tibble with one row per evaluation, including EVALID, EVAL_TYPE, REPORT_YEAR, and POPULATION_NAME, which is a city or a state's urban areas for Urban FIA, and a state for standard FIA. In standard FIA an EVALID can have several types, and has one row for each.
#'
#' The meas_year functions return a tibble with one row per EVALID, and the median, first, and last year its plots were measured (MEAS_YEAR_MEDIAN, MEAS_YEAR_MIN, MEAS_YEAR_MAX) and the number of plots (N_PLOTS).
#' @order 3
#' @export
#'
#' @details
#' The types of evaluation (EVAL_TYPE) are listed in [ufia_select_evals()] and [fia_select_evals()].
#'
#' @references
#' Urban FIADB user guide v13.0, section 4.10 (POP_STRATUM_CALC). FIADB user guide v9.4, sections 9.2 (POP_EVAL), 9.5 (POP_EVAL_TYP), and 9.6 (POP_PLOT_STRATUM_ASSGN).
#'
#' @inheritSection fia_get FIA user guides
#' @seealso [ufia_select_evals()] and [fia_select_evals()] to choose one evaluation for each population
#' @examples
#' \dontrun{
#' # which cities have Urban FIA data?
#' ufia_evals() |> dplyr::distinct(POPULATION_NAME)
#' ufia_eval_meas_year()
#'
#' # FIA in Maryland
#' fia_evals('MD')
#' fia_eval_meas_year('242101')
#' }
fia_evals <- function(states = NULL, dir = getOption('fia.dir', 'FIADB_CSV')) {
  types <- fia_read('POP_EVAL_TYP', states, dir = dir) |>
    select(EVAL_CN, EVAL_TYPE = EVAL_TYP)

  fia_read('POP_EVAL', states, dir = dir) |>
    select(
        EVAL_CN = CN, EVALID, EVAL_NAME = EVAL_DESCR, POPULATION_NAME = LOCATION_NM
      , STATECD, START_INVYR, REPORT_YEAR = END_INVYR
    ) |>
    inner_join(types, by = 'EVAL_CN', relationship = 'one-to-many') |>
    select(-EVAL_CN) |>
    relocate(EVAL_TYPE, .after = EVALID)
}

#' @rdname fia_evals
#' @order 1
#' @export
ufia_evals <- function(dir = getOption('ufia.dir', 'FIADB_URBAN_ENTIRE_CSV')) {
  # the type is the end of the EVALID. One ends in Cur instead of Curr.
  ufia_read('POP_STRATUM_CALC', dir = dir) |>
    distinct(
        EVALID, EVAL_NAME, EVAL_GRP_NAME, REPORT_YEAR, POPULATION_NAME
      , POPULATION_ACRES, EVAL_DESCRIPTION
    ) |>
    mutate(
        EVAL_TYPE = stringr::str_extract(EVALID, '(All|Curr?|FS|Invs)$') |>
          stringr::str_replace('^Cur$', 'Curr')
      , .after = EVALID
    )
}

#' @rdname fia_evals
#' @order 4
#' @export
fia_eval_meas_year <- function(evalids, dir = getOption('fia.dir', 'FIADB_CSV')) {
  evalids <- as.character(evalids)
  plot_years <- fia_read('PLOT', evalids, dir = dir) |> select(PLT_CN = CN, MEAS_YEAR = MEASYEAR)

  fia_read('POP_PLOT_STRATUM_ASSGN', evalids, fia_assgn_cols, dir) |>
    filter(EVALID %in% evalids) |>
    summarize_meas_year(plot_years)
}

#' @rdname fia_evals
#' @order 2
#' @export
ufia_eval_meas_year <- function(evalids = NULL, dir = getOption('ufia.dir', 'FIADB_URBAN_ENTIRE_CSV')) {
  strata <- ufia_read('POP_STRATUM_CALC', dir = dir) |> select(PSC_CN = CN, EVALID)
  if (!is.null(evalids)) strata <- filter(strata, EVALID %in% evalids)
  plot_years <- ufia_read('ID_PLOT', dir = dir) |> select(PLT_CN = CN, MEAS_YEAR)

  ufia_read('ID_PLOT_STRAT_CALC_ASSGN', dir = dir) |>
    select(PLT_CN, PSC_CN) |>
    inner_join(strata, by = 'PSC_CN') |>
    summarize_meas_year(plot_years)
}

# the columns of POP_PLOT_STRATUM_ASSGN that are used, so it is only read once
fia_assgn_cols <- c('PLT_CN', 'STRATUM_CN', 'EVALID')

summarize_meas_year <- function(assignments, plot_years) {
  assignments |>
    inner_join(plot_years, by = 'PLT_CN') |>
    summarise(
        MEAS_YEAR_MEDIAN = stats::median(MEAS_YEAR, na.rm = TRUE)
      , MEAS_YEAR_MIN = min(MEAS_YEAR, na.rm = TRUE)
      , MEAS_YEAR_MAX = max(MEAS_YEAR, na.rm = TRUE)
      , N_PLOTS = n()
      , .by = EVALID
    )
}
