# extract text from within parentheses
# from: https://community.rstudio.com/t/extract-text-between-brakets/43448/6
#' extract text from within parentheses
#'
#' @description
#' This finds and extracts the text between "(" and ")". When there is more than one set of parentheses only the text in the first set is returned. Parentheses inside the first set are kept, up to one level deep.
#'
#' @param string_w_parens character vector of strings containing parentheses with text to be extracted
#' @return a character vector the same length as string_w_parens, with NA where there are no parentheses
#' @export
#'
#' @examples
#' # extract text from within parentheses
#' # based on
#' # https://community.rstudio.com/t/extract-text-between-brakets/43448/6
#' (letters_df <- data.frame(LETTERS, with_parens = paste0('(', LETTERS, ')')))
#' letters_df |> dplyr::mutate(full_circle = text_in_parens(with_parens))
#'
#' text_in_parens('Baltimore (MD)')
#' text_in_parens('no parentheses here')       # NA
#' text_in_parens('first (a) and second (b)')  # only the first, a
#' text_in_parens('nested (a (b) c)')          # a (b) c
text_in_parens <-
  function(string_w_parens){
    # text without parentheses, or with a complete inner set of them
    stringr::str_extract(string = string_w_parens
                         , pattern = "(?<=\\()(?:[^()]|\\([^()]*\\))*(?=\\))")
    }
