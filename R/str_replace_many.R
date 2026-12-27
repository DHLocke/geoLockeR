#' replace many patterns in a string at once
#'
#' @description
#' This function does what stringr::str_replace_all() does, but accepts many from and to replacements at once, each written as an argument.
#'
#' @details
#' Patterns are regular expressions, so special characters such as . and ( need escaping, as in "\\\\.". Replacements are made in the order given, so a later pattern also applies to the result of an earlier one.
#'
#' Thanks Josiah Parry @josiahparry
#' originally posted here https://gist.github.com/JosiahParry/7d953f4af6848e7012566f7abfc63473
#'
#' @import rlang
#' @import cli
#' @import stringr
#' @param string the vector or data frame column to apply find/replacements upon
#' @param ... replacements, each written as "pattern" = "replacement". Every one needs a name, and every replacement must be a single string.
#'
#' @return a character vector the same length as string, with all replacements made. With no replacements, string is returned unchanged.
#' @export
#'
#' @examples
#' str_replace_many("del hello wor!d", "del " = "", "!" = "l")
#'
#' # clean a data frame column
#' data.frame(street = c('Main St.', 'Park Ave.')) |>
#'   dplyr::mutate(street = str_replace_many(street, "St\\." = "Street", "Ave\\." = "Avenue"))
#'
#' # splice in replacements that are stored in a list or named vector
#' fixes <- c("colour" = "color", "grey" = "gray")
#' str_replace_many("colour me grey", !!!fixes)
str_replace_many <- function(string, ...) {
  replacements <- rlang::list2(...)
  patterns <- rlang::names2(replacements)
  if (anyNA(patterns) || any(!nzchar(patterns))) {
    cli::cli_abort("All arguments passed to {.arg ...} must be named")
  }
  if (!all(vapply(replacements, rlang::is_string, logical(1)))) {
    cli::cli_abort("All replacements passed to {.arg ...} must be single strings")
  }
  if (length(replacements) == 0) {
    return(string)
  }

  stringr::str_replace_all(string, unlist(replacements))
}
