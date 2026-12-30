#' Add labels to Urban FIA and FIA codes
#'
#' @description
#' Adds a readable label next to each code column. `ufia_decode()` is for the Urban FIA tables and `fia_decode()` is for the standard FIA tables.
#'
#' Most codes get one new column, such as OWNGRPCD_LABEL. The species code SPCD gets three: SPCD_COMMON_NAME, SPCD_SCIENTIFIC_NAME, and SPCD_GENUS. Tables with STATECD, UNITCD, and COUNTYCD also get the county name, COUNTYNM.
#'
#' @param df a table with FIA code columns
#' @param ref_map which reference table explains each code, a table like [ufia_ref_map] or [fia_ref_map]
#' @param overrides rows in the same layout as `ref_map` that take priority over it, see the examples
#' @inheritParams fia_read
#'
#' @return `df` with label columns added. No rows are added or removed. Codes that are not in the reference table get an NA label. Columns that already have labels are left alone.
#' @order 2
#' @export
#'
#' @details
#' Codes are compared as numbers, because some tables store them as 22500.0 and the reference tables as 22500.
#'
#' [ufia_plots()] and [fia_plots()] do this for you, unless `decode = FALSE`.
#'
#' @references
#' Urban FIADB user guide v13.0, chapter 5 (reference tables). FIADB user guide v9.4, section 2.3 (COUNTY) and chapter 11 (reference tables).
#'
#' @inheritSection fia_get FIA user guides
#' @seealso [ufia_ref_map] and [fia_ref_map] for the codes that are labeled
#' @examples
#' \dontrun{
#' # Urban FIA
#' ufia_read('ID_MOTHER_TREE') |> ufia_decode()
#'
#' # seedlings have their own reference table for IS_PLANTED
#' ufia_read('ID_SEEDLING') |>
#'   ufia_decode(
#'     overrides = data.frame(
#'         code_col  = 'IS_PLANTED'
#'       , ref_table = 'REF_SEEDLING_PLANTED'
#'       , ref_key   = 'VALUE'
#'     )
#'   )
#'
#' # FIA
#' fia_read('COND', 'MD') |> fia_decode()
#' }
fia_decode <- function(df, ref_map = fia_ref_map, overrides = NULL, dir = getOption('fia.dir', 'FIADB_CSV')) {
  # counties are only read for the states in df
  add_labels(df, ref_map, overrides, \(table) fia_read(table, df, dir = dir), 'COUNTY')
}

#' @rdname fia_decode
#' @order 1
#' @export
ufia_decode <- function(df, ref_map = ufia_ref_map, overrides = NULL, dir = getOption('ufia.dir', 'FIADB_URBAN_ENTIRE_CSV')) {
  add_labels(df, ref_map, overrides, \(table) ufia_read(table, dir = dir), 'REF_COUNTY')
}

# Columns to use as labels, for the reference tables without a MEANING column.
# The names are added to the code column, as in SPCD_COMMON_NAME.
ref_label_cols <- list(
    REF_SPECIES = c(COMMON_NAME = 'COMMON_NAME', SCIENTIFIC_NAME = 'SCIENTIFIC_NAME', GENUS = 'GENUS')
  , REF_SPECIES_GROUP = c(LABEL = 'NAME')
  , REF_DAMAGE_AGENT = c(LABEL = 'COMMON_NAME')
)

# reader is a function that reads a table by name
add_labels <- function(df, ref_map, overrides, reader, county_table) {
  # overrides go first, so distinct() keeps them
  todo <- bind_rows(overrides, ref_map) |>
    distinct(code_col, .keep_all = TRUE) |>
    filter(code_col %in% names(df))

  for (i in seq_len(nrow(todo))) {
    col <- todo$code_col[i]
    labels <- ref_label_cols[[todo$ref_table[i]]] %||% c(LABEL = 'MEANING')
    names(labels) <- paste0(col, '_', names(labels))
    if (any(names(labels) %in% names(df))) next

    ref <- reader(todo$ref_table[i]) |>
      select(.key = all_of(todo$ref_key[i]), all_of(labels)) |>
      mutate(.key = suppressWarnings(as.numeric(.key))) |>
      filter(!is.na(.key))

    df <- df |>
      mutate(.key = suppressWarnings(as.numeric(.data[[col]]))) |>
      left_join(ref, by = '.key', relationship = 'many-to-one') |>
      select(-'.key') |>
      relocate(all_of(names(labels)), .after = all_of(col))
  }

  # counties have a three-part key
  county_key <- c('STATECD', 'UNITCD', 'COUNTYCD')
  if (all(county_key %in% names(df)) && !'COUNTYNM' %in% names(df) && nrow(df) > 0) {
    counties <- reader(county_table) |>
      distinct(across(all_of(county_key)), .keep_all = TRUE) |>
      select(all_of(county_key), COUNTYNM)
    df <- df |>
      left_join(counties, by = county_key, relationship = 'many-to-one') |>
      relocate(COUNTYNM, .after = COUNTYCD)
  }
  df
}
