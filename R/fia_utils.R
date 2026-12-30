# Helpers shared by the ufia_ and fia_ functions. None of these are exported.

#' @importFrom dplyr across all_of any_of arrange bind_rows desc distinct
#' @importFrom dplyr everything filter inner_join left_join mutate n relocate
#' @importFrom dplyr rename select slice_head slice_max summarise transmute
NULL

# FIADB column names used inside dplyr verbs, so R CMD check knows about them
utils::globalVariables(c(
    '.key', 'ADJ_FACTOR_MACR', 'ADJ_FACTOR_MICR', 'ADJ_FACTOR_SUBP'
  , 'AREA_USED', 'CN', 'COUNTYCD', 'COUNTYNM', 'END_INVYR', 'ESTN_UNIT'
  , 'ESTN_UNIT_ACRES', 'ESTN_UNIT_CN', 'ESTN_UNIT_DESCR', 'ESTN_UNIT_NAME'
  , 'EVALID', 'EVAL_CN', 'EVAL_DESCR', 'EVAL_DESCRIPTION', 'EVAL_GRP_NAME'
  , 'EVAL_NAME', 'EVAL_TYP', 'EVAL_TYPE', 'EXPNS', 'LOCATION_NM', 'MEASYEAR'
  , 'MEAS_YEAR', 'P1PNTCNT_EU', 'P1POINTCNT', 'P2POINTCNT'
  , 'PLT_CN', 'POPULATION_ACRES', 'POPULATION_NAME', 'PSC_CN', 'REPORT_YEAR'
  , 'START_INVYR', 'STATECD', 'STRATUMCD', 'STRATUM_ACRES', 'STRATUM_CN'
  , 'STRATUM_DESCR', 'STRATUM_LABEL', 'STRATUM_MACROPLOT_ADJ_FACTOR'
  , 'STRATUM_MICROPLOT_ADJ_FACTOR', 'STRATUM_NAME', 'STRATUM_PLOT_COUNT'
  , 'STRATUM_SUBPLOT_ADJ_FACTOR', 'STRATUM_WEIGHT', 'YEAR_GAP'
  , 'code_col'
))

# Tables already read in this session, so each CSV is read from disk only once
fia_cache  <- new.env(parent = emptyenv())
ufia_cache <- new.env(parent = emptyenv())

# FIPS state codes (STATECD in every standard FIADB table) and the two-letter
# prefixes of the DataMart file names. [FIADB v9.4 section 2.4.6 STATECD]
fia_state_codes <- c(
    AL = 1, AK = 2, AZ = 4, AR = 5, CA = 6, CO = 8, CT = 9, DE = 10, DC = 11
  , FL = 12, GA = 13, HI = 15, ID = 16, IL = 17, IN = 18, IA = 19, KS = 20
  , KY = 21, LA = 22, ME = 23, MD = 24, MA = 25, MI = 26, MN = 27, MS = 28
  , MO = 29, MT = 30, NE = 31, NV = 32, NH = 33, NJ = 34, NM = 35, NY = 36
  , NC = 37, ND = 38, OH = 39, OK = 40, OR = 41, PA = 42, RI = 44, SC = 45
  , SD = 46, TN = 47, TX = 48, UT = 49, VT = 50, VA = 51, WA = 53, WV = 54
  , WI = 55, WY = 56, PR = 72, VI = 78
)

# Which state files does something need? x is state abbreviations ("MD"),
# STATECD (24), EVALIDs ("242101", where the state is every digit before the
# last four), or a data frame with a STATECD or EVALID column. Returns sorted
# abbreviations, or NULL when x is NULL.
fia_states <- function(x) {
  if (is.null(x)) return(NULL)
  if (is.data.frame(x)) {
    x <- if ('STATECD' %in% names(x)) x$STATECD else x[['EVALID']]
  }
  x <- unique(x[!is.na(x)])
  if (length(x) == 0) {
    cli::cli_abort("There are no states to read. Is the table empty?")
  }
  if (is.character(x) && all(grepl('^[A-Za-z]{2}$', x))) return(sort(unique(toupper(x))))

  codes <- suppressWarnings(as.numeric(x))
  codes <- ifelse(codes < 100, codes, codes %/% 10000) # STATECD or EVALID
  unknown <- x[!codes %in% fia_state_codes]
  if (length(unknown) > 0) {
    cli::cli_abort("Unknown state{?s}: {.val {as.character(unknown)}}.")
  }
  sort(unique(names(fia_state_codes)[match(codes, fia_state_codes)]))
}

# Read one FIA CSV. The CN keys are 15 to 16 digit text identifiers, so they and
# EVALID are read as character. Other types are guessed from (nearly) the whole
# file, so a column that starts out empty is not mistaken for logical.
read_fia_csv <- function(path, cols = NULL) {
  header <- names(readr::read_csv(path, n_max = 0, show_col_types = FALSE))
  if (!is.null(cols)) header <- intersect(header, cols)
  keys <- header[grepl('(^|_)CN$', header) | header == 'EVALID']
  types <- rlang::set_names(rep(list(readr::col_character()), length(keys)), keys)

  readr::read_csv(
      path
    , col_types = do.call(readr::cols, c(list(.default = readr::col_guess()), types))
    , col_select = if (is.null(cols)) everything() else any_of(cols)
    , guess_max = 1e6
    , show_col_types = FALSE
    , progress = FALSE
  )
}

# The tidylog version of a dplyr verb, which prints a summary, or the dplyr one
# when verbose is FALSE or tidylog is not installed. label names the step.
fia_verb <- function(fn, verbose, label = NULL) {
  if (verbose && requireNamespace('tidylog', quietly = TRUE)) {
    if (!is.null(label)) message('-- ', label)
    getExportedValue('tidylog', fn)
  } else {
    getExportedValue('dplyr', fn)
  }
}

# Join a parent table, such as conditions, onto a child table, such as trees,
# through a foreign key. Only the parent columns the child does not have are
# added, so there are no .x and .y duplicates. The join is many-to-one, so it
# stops when a parent key is not unique instead of silently adding rows.
join_parent <- function(child, parent, by, parent_key = by, type = c('left', 'inner'), label = by, verbose = FALSE) {
  type <- match.arg(type)
  if (parent_key != by) parent <- rename(parent, !!by := all_of(parent_key))
  keep <- c(by, setdiff(names(parent), names(child)))
  join <- fia_verb(paste0(type, '_join'), verbose, label)
  join(child, select(parent, all_of(keep)), by = by, relationship = 'many-to-one')
}

# EVALIDs from the output of the select_evals functions, or as they are
get_evalids <- function(evals) {
  unique(as.character(if (is.data.frame(evals)) evals$EVALID else evals))
}
