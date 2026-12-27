#' Not in, the opposite of %in%
#'
#' @description
#' Tests which elements of one vector are missing from another. It is the complement of `%in%`, and works like dplyr::anti_join() but for vectors instead of data frames.
#'
#' @param x vector of values to look for
#' @param table vector of values to look in
#'
#' @return a logical vector the same length as x: TRUE where the element is not in table, and FALSE where it is. Use it inside `[` or dplyr::filter() to keep the elements that are not in table.
#' @export
#'
#' @examples
#' vowels <- c('A', 'E', 'I', 'O', 'U')
#' LETTERS %nin% vowels                         # TRUE for each consonant
#' (consonants <- LETTERS[LETTERS %nin% vowels]) # the consonants themselves
#'
#' # drop rows from a data frame
#' # warpbreaks has tension values of L, M, and H
#' tension_to_drop <- c('L', 'M')
#' warpbreaks |> dplyr::filter(tension %nin% tension_to_drop)
#'
#' # missing values are matched like any other value, as they are with %in%
#' c(1, NA) %nin% c(1, 2)
#' c(1, NA) %nin% c(1, NA)
`%nin%` <- function(x, table) {
  !(x %in% table)
}
