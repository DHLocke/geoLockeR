# Helpers shared by the fia_ and ufia_ functions. None of these are exported.

#' @importFrom dplyr across all_of any_of bind_rows distinct everything filter
#' @importFrom dplyr inner_join left_join mutate n relocate select summarise
NULL

# FIADB column names used inside dplyr verbs, so R CMD check knows about them
utils::globalVariables(c(
    '.key', 'CN', 'COUNTYCD', 'COUNTYNM', 'END_INVYR', 'EVALID'
  , 'EVAL_CN', 'EVAL_DESCR', 'EVAL_DESCRIPTION', 'EVAL_GRP_NAME', 'EVAL_NAME'
  , 'EVAL_TYP', 'EVAL_TYPE', 'LOCATION_NM', 'MEASYEAR', 'MEAS_YEAR'
  , 'PLT_CN', 'POPULATION_ACRES', 'POPULATION_NAME', 'PSC_CN', 'REPORT_YEAR'
  , 'START_INVYR', 'STATECD', 'code_col'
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
