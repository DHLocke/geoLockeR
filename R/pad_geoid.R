#' Restore leading zeros in US Census GEOIDs
#'
#' @description
#' GEOIDs for states like Alabama (01) and California (06) lose their leading zero when they are read as numbers, for example by a spreadsheet, and then fail to join to other data. This puts the zeros back and returns text. GEOIDs that cannot be repaired are assigned NA by default, with a warning, but can be assigned a chosen value with the "invalid" argument.
#'
#' @param geoid vector of GEOIDs, as numbers or text
#' @param level the geography, which sets the length: "state" (2 digits), "county" (5), "tract" (11), "block group" (12), "block" (15), "place" (7), or "zcta" (5)
#' @param invalid value given to GEOIDs that have the wrong length or contain anything other than digits
#'
#' @return a character vector the same length as geoid. Missing values stay missing.
#' @export
#'
#' @details
#' Only the zeros a GEOID can really lose are replaced, so a GEOID that is too short for another reason is flagged instead of padded into a wrong one. That is one zero, except for ZIP Code Tabulation Areas, which can start with two (00601, in Puerto Rico).
#'
#' This checks the format only, not whether the place exists.
#'
#' @examples
#' pad_geoid(6037, level = 'county')           # Los Angeles County, "06037"
#' pad_geoid(c(1, 6, 24), level = 'state')     # "01" "06" "24"
#' pad_geoid('6037206031', level = 'tract')    # "06037206031"
#' pad_geoid(c(601, 21201), level = 'zcta')    # "00601" "21201"
#'
#' # too short to be a county, so flagged with a warning
#' pad_geoid(c(6037, 37), level = 'county')
#' pad_geoid(c(6037, 37), level = 'county', invalid = 'Not a county')
pad_geoid <- function(geoid, level, invalid = NA) {
  widths <- c(state = 2, county = 5, tract = 11, `block group` = 12, block = 15, place = 7, zcta = 5)
  level <- rlang::arg_match0(level, names(widths))
  width <- widths[[level]]
  zeros <- if (level == 'zcta') 2 else 1 # the most leading zeros that can be lost

  missing_in <- is.na(geoid)
  digits <-
    if (is.numeric(geoid)) {
      # as.character() would turn 100000 into 1e+05
      ifelse(geoid %% 1 == 0, sprintf('%.0f', geoid), 'not a whole number')
    } else {
      trimws(as.character(geoid))
    }

  padded <- paste0(strrep('0', pmax(width - nchar(digits), 0)), digits)

  valid <-
    grepl('^[0-9]+$', digits) &
    nchar(digits) <= width &
    nchar(digits) >= width - zeros &
    !grepl(paste0('^0{', zeros + 1, '}'), padded)

  is_invalid <- !valid & !missing_in
  if (any(is_invalid)) {
    cli::cli_warn("{sum(is_invalid)} value{?s} cannot be a {level} GEOID, which has {width} digits.")
  }

  padded[is_invalid] <- invalid
  padded[missing_in] <- NA
  as.character(padded)
}
