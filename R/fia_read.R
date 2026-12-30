#' Read Urban FIA and FIA tables
#'
#' @description
#' Read a table by name from a folder of FIA CSVs, and keep it in memory so later calls are instant. `ufia_read()` is for the Urban FIA tables, which [ufia_get()] downloads. `fia_read()` is for the standard FIA tables, such as the ones [fia_get()] downloads.
#'
#' Sequence numbers (CN and every column ending in _CN) and EVALID are read as character, because they are identifiers with up to 16 digits. Other column types are guessed from the whole file, so sparse columns are not mistaken for logical.
#'
#' @param table the name of a table without '.csv', such as `'ID_TREE'` or `'REF_SPECIES'`. For `fia_read()`, leave off the state too: `'TREE'`, not `'MD_TREE'`.
#' @param states which states to read: abbreviations (`c('MD', 'VA')`), state FIPS codes (24), or EVALIDs. By default, every state in the folder, which can be large. Ignored for tables that start with REF_, which are national.
#' @param cols names of the columns to read. By default, all of them. Names that are not in the file are ignored. TREE has about 200 columns, so reading only a few saves a lot of memory.
#' @param dir the folder holding the CSVs. By default, `'FIADB_URBAN_ENTIRE_CSV'` for `ufia_read()` and `'FIADB_CSV'` for `fia_read()`, both in the working directory. See Details to change it everywhere at once.
#' @param refresh if TRUE, reads the file again even if it is in memory. Use this after replacing the CSVs with a newer download.
#'
#' @return a tibble. `fia_read()` stacks the states into one table; a column that was read as different types in different states becomes character. The clear_cache functions return nothing.
#' @order 3
#' @export
#'
#' @details
#' Every function that reads FIA tables has a `dir` argument. To set it once for all of them, use options, for example at the top of a script or in .Rprofile:
#'
#' ```r
#' options(
#'     ufia.dir = '~/FIA/FIADB_URBAN_ENTIRE_CSV'
#'   , fia.dir  = '~/FIA/FIADB_CSV'
#' )
#' ```
#'
#' `ufia_clear_cache()` and `fia_clear_cache()` free the memory used by the tables. This is useful between states, when looping over many of them.
#'
#' @references
#' Urban FIADB user guide v13.0, section 1.3 (keys) and chapters 2 to 5 (tables). FIADB user guide v9.4, chapter 1.
#'
#' @inheritSection fia_get FIA user guides
#' @seealso [ufia_get()] and [fia_get()] to download the tables, and [ufia_decode()] and [fia_decode()] to add labels
#' @examples
#' \dontrun{
#' # Urban FIA
#' ufia_read('ID_PLOT')
#'
#' # standard FIA
#' fia_read('PLOT', 'MD')
#' fia_read('TREE', c('MD', 'DE'), cols = c('CN', 'PLT_CN', 'SPCD', 'DIA'))
#'
#' # free the memory
#' ufia_clear_cache()
#' fia_clear_cache()
#' }
fia_read <- function(table, states = NULL, cols = NULL, dir = getOption('fia.dir', 'FIADB_CSV'), refresh = FALSE) {
  states <- if (startsWith(table, 'REF_')) NULL else fia_states(states)

  key <- cache_key(dir, table, states, cols)
  if (!refresh && exists(key, envir = fia_cache, inherits = FALSE)) {
    return(get(key, envir = fia_cache))
  }

  one_file <- file.path(dir, paste0(table, '.csv'))
  if (!is.null(states)) {
    paths <- file.path(dir, paste0(states, '_', table, '.csv'))
  } else if (startsWith(table, 'REF_') || file.exists(one_file)) {
    paths <- one_file
  } else {
    paths <- list.files(dir, pattern = paste0('^[A-Z]{2}_', table, '\\.csv$'), full.names = TRUE)
    if (length(paths) > 1) {
      cli::cli_inform("Reading {table} for all {length(paths)} states in {.path {dir}}. Use {.arg states} to read fewer.")
    }
  }
  if (length(paths) == 0) paths <- one_file
  check_files(paths)

  parts <- purrr::map(paths, read_fia_csv, cols = cols)

  # columns with different types in different states become character
  types <- purrr::map(parts, \(x) purrr::map_chr(x, \(column) class(column)[1])) |> bind_rows()
  mixed <- names(types)[purrr::map_lgl(types, \(x) dplyr::n_distinct(x, na.rm = TRUE) > 1)]
  out <- parts |>
    purrr::map(\(x) mutate(x, across(any_of(mixed), as.character))) |>
    bind_rows()

  assign(key, out, envir = fia_cache)
  out
}

#' @rdname fia_read
#' @order 1
#' @export
ufia_read <- function(table, cols = NULL, dir = getOption('ufia.dir', 'FIADB_URBAN_ENTIRE_CSV'), refresh = FALSE) {
  key <- cache_key(dir, table, NULL, cols)
  if (!refresh && exists(key, envir = ufia_cache, inherits = FALSE)) {
    return(get(key, envir = ufia_cache))
  }

  path <- file.path(dir, paste0(table, '.csv'))
  check_files(path)

  out <- read_fia_csv(path, cols)
  assign(key, out, envir = ufia_cache)
  out
}

#' @rdname fia_read
#' @order 4
#' @export
fia_clear_cache <- function() {
  rm(list = ls(fia_cache, all.names = TRUE), envir = fia_cache)
  invisible(NULL)
}

#' @rdname fia_read
#' @order 2
#' @export
ufia_clear_cache <- function() {
  rm(list = ls(ufia_cache, all.names = TRUE), envir = ufia_cache)
  invisible(NULL)
}

# a table in memory is identified by its folder, name, states, and columns
cache_key <- function(dir, table, states, cols) {
  paste(c(normalizePath(dir, mustWork = FALSE), table, states, '|', sort(cols)), collapse = '_')
}

check_files <- function(paths, call = rlang::caller_env()) {
  missing <- paths[!file.exists(paths)]
  if (length(missing) > 0) {
    cli::cli_abort(c(
        "Cannot find {.path {missing}}."
      , "i" = "Check {.arg dir}, the folder holding the FIA CSVs."
    ), call = call)
  }
}
