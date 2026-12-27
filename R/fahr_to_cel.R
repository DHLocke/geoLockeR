#' convert Fahrenheit to Celsius
#'
#' @param fahr number or vector of degrees Fahrenheit
#' @return the degrees Celsius
#' @export
#'
#' @seealso [cel_to_fahr()] for the opposite conversion
#'
#' @examples
#' fahr_to_cel(32)  # 0
#' fahr_to_cel(212)  # 100
#' fahr_to_cel(-40)  # -40
#'
#' # vectors and data frame columns work too
#' fahr_to_cel(c(32, 212))
#' data.frame(city = c('Baltimore', 'Burlington'), high_f = c(88, 81)) |>
#'   dplyr::mutate(high_c = fahr_to_cel(high_f))
fahr_to_cel <- function(fahr) {
  (fahr - 32) * (5/9)
}
