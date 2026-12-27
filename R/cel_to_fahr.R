#' convert Celsius to Fahrenheit
#'
#' @param celsius number or vector of degrees Celsius
#' @return the degrees Fahrenheit
#' @export
#'
#' @seealso [fahr_to_cel()] for the opposite conversion
#'
#' @examples
#' cel_to_fahr(0)  # 32
#' cel_to_fahr(100)  # 212
#' cel_to_fahr(-40)  # -40
#'
#' # vectors and data frame columns work too
#' cel_to_fahr(c(0, 100))
#' data.frame(city = c('Baltimore', 'Burlington'), high_c = c(31, 27)) |>
#'   dplyr::mutate(high_f = cel_to_fahr(high_c))
cel_to_fahr <- function(celsius) {
  (9/5) * celsius + 32
}
