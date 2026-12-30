#' Get the Urban FIA or FIA plots in an evaluation
#'
#' @description
#' Makes the plot frame: every plot in the evaluations you choose, with the stratum, acres, and adjustment factors needed for estimates.
#'
#' `ufia_plots()` is for Urban FIA and `fia_plots()` is for standard FIA. Both use the same names for the estimation columns, so what follows works on either.
#'
#' @param evals the output of [ufia_select_evals()] or [fia_select_evals()], or a character vector of EVALIDs. For `ufia_plots()`, NULL (the default) returns every plot without the estimation columns.
#' @param decode if TRUE, the default, adds labels with [ufia_decode()] or [fia_decode()]
#' @param verbose if TRUE, and the tidylog package is installed, reports how many rows each join and filter matched. Turn this off everywhere with `options(ufia.verbose = FALSE)`.
#' @inheritParams fia_read
#'
#' @return a tibble with one row per plot for each evaluation. The columns include:
#' * SOURCE: "standard" or "urban", to tell the two apart when they are combined
#' * PLT_CN: the plot, for a single visit
#' * EVALID, EVAL_NAME, REPORT_YEAR, POPULATION_NAME: the evaluation
#' * ESTN_UNIT_NAME, ESTN_UNIT_ACRES: the estimation unit
#' * STRATUM_NAME, STRATUM_WEIGHT, STRATUM_ACRES, EXPNS (acres per plot): the stratum
#' * STRATUM_SUBPLOT_ADJ_FACTOR, STRATUM_MICROPLOT_ADJ_FACTOR, and for standard FIA, STRATUM_MACROPLOT_ADJ_FACTOR: the adjustments for the parts of plots that could not be sampled
#' * every column of ID_PLOT for Urban FIA, or PLOT for standard FIA
#' @order 2
#' @export
#'
#' @details
#' The coordinates (LAT and LON) are the public ones, which are moved by up to about a mile, and some are swapped with a similar plot in the same county.
#'
#' Some urban inventories reuse standard FIA plots that fall inside the city. Check for overlap before adding urban and standard totals for the same place. Use SOURCE together with PLT_CN to identify plots in combined data, because the two databases are numbered separately.
#'
#' @references
#' Urban FIADB user guide v13.0, sections 3.6 (ID_PLOT), 3.9 (ID_PLOT_STRAT_CALC_ASSGN), and 4.10 (POP_STRATUM_CALC). FIADB user guide v9.4, sections 2.4 (PLOT), 9.1 (POP_ESTN_UNIT), 9.6 (POP_PLOT_STRATUM_ASSGN), and 9.7 (POP_STRATUM).
#'
#' @inheritSection fia_get FIA user guides
#' @seealso [ufia_select_evals()] and [fia_select_evals()] to choose the evaluations
#' @examples
#' \dontrun{
#' # Urban FIA plots in Baltimore
#' ufia_select_evals('Curr', populations = 'Baltimore, Maryland Urban Area') |>
#'   ufia_plots()
#'
#' # standard FIA plots in Maryland
#' fia_select_evals('EXPVOL', states = 'MD') |> fia_plots()
#' }
fia_plots <- function(evals, decode = TRUE, verbose = getOption('ufia.verbose', TRUE), dir = getOption('fia.dir', 'FIADB_CSV')) {
  evalids <- get_evalids(evals)

  evaluations <- fia_evals(evalids, dir) |>
    filter(EVALID %in% evalids) |>
    distinct(EVALID, EVAL_NAME, REPORT_YEAR, POPULATION_NAME)
  check_evalids(evalids, evaluations$EVALID)

  units <- fia_read('POP_ESTN_UNIT', evalids, dir = dir) |>
    transmute(
        ESTN_UNIT_CN = CN
      , ESTN_UNIT_NAME = paste0(ESTN_UNIT, ': ', ESTN_UNIT_DESCR)
      , ESTN_UNIT_ACRES = AREA_USED
      , P1PNTCNT_EU
    )
  strata <- fia_read('POP_STRATUM', evalids, dir = dir) |>
    filter(EVALID %in% evalids) |>
    transmute(
        STRATUM_CN = CN
      , ESTN_UNIT_CN
      , STRATUM_NAME = as.character(STRATUMCD)
      , STRATUM_LABEL = STRATUM_DESCR
      , P1POINTCNT
      , P2POINTCNT
      , EXPNS
      , STRATUM_SUBPLOT_ADJ_FACTOR = ADJ_FACTOR_SUBP
      , STRATUM_MICROPLOT_ADJ_FACTOR = ADJ_FACTOR_MICR
      , STRATUM_MACROPLOT_ADJ_FACTOR = ADJ_FACTOR_MACR
    ) |>
    join_parent(units, 'ESTN_UNIT_CN', label = 'POP_STRATUM -> POP_ESTN_UNIT', verbose = verbose) |>
    mutate(
        STRATUM_WEIGHT = P1POINTCNT / P1PNTCNT_EU
      , STRATUM_ACRES = EXPNS * P2POINTCNT
    )

  plots <- fia_read('PLOT', evalids, dir = dir) |> rename(PLT_CN = CN)
  frame <- fia_read('POP_PLOT_STRATUM_ASSGN', evalids, fia_assgn_cols, dir) |>
    filter(EVALID %in% evalids) |>
    join_parent(strata, 'STRATUM_CN', type = 'inner', label = 'plot assignments -> POP_STRATUM', verbose = verbose) |>
    join_parent(evaluations, 'EVALID', label = 'plot assignments -> POP_EVAL', verbose = verbose) |>
    join_parent(plots, 'PLT_CN', type = 'inner', label = 'evaluation frame -> PLOT', verbose = verbose)

  if (decode) frame <- fia_decode(frame, dir = dir)
  mutate(frame, SOURCE = 'standard', .before = 1)
}

#' @rdname fia_plots
#' @order 1
#' @export
ufia_plots <- function(evals = NULL, decode = TRUE, verbose = getOption('ufia.verbose', TRUE), dir = getOption('ufia.dir', 'FIADB_URBAN_ENTIRE_CSV')) {
  frame <- ufia_read('ID_PLOT', dir = dir) |> rename(PLT_CN = CN)

  if (!is.null(evals)) {
    evalids <- get_evalids(evals)
    strata <- ufia_read('POP_STRATUM_CALC', dir = dir) |>
      filter(EVALID %in% evalids) |>
      select(
          PSC_CN = CN, EVALID, EVAL_NAME, REPORT_YEAR, POPULATION_NAME
        , ESTN_UNIT_NAME, ESTN_UNIT_ACRES, STRATUM_NAME, STRATUM_LABEL
        , STRATUM_ACRES, STRATUM_PLOT_COUNT, EXPNS, STRATUM_WEIGHT
        , STRATUM_SUBPLOT_ADJ_FACTOR, STRATUM_MICROPLOT_ADJ_FACTOR
      )
    check_evalids(evalids, strata$EVALID)

    frame <- ufia_read('ID_PLOT_STRAT_CALC_ASSGN', dir = dir) |>
      select(PLT_CN, PSC_CN) |>
      join_parent(strata, 'PSC_CN', type = 'inner', label = 'plot assignments -> chosen evaluations', verbose = verbose) |>
      select(-PSC_CN) |>
      join_parent(frame, 'PLT_CN', type = 'inner', label = 'evaluation frame -> ID_PLOT', verbose = verbose)
  }

  if (decode) frame <- ufia_decode(frame, dir = dir)
  mutate(frame, SOURCE = 'urban', .before = 1)
}

check_evalids <- function(evalids, found, call = rlang::caller_env()) {
  missing <- setdiff(evalids, found)
  if (length(missing) > 0) {
    cli::cli_abort("Cannot find EVALID {.val {missing}}.", call = call)
  }
}
