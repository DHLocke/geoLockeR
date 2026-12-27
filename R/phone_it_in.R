#' clean up US phone numbers
#'
#' @description
#' Standardize 7 and 10 digit numbers to have consistent formatting without parentheses, with dashes between the 3rd and 4th digits and between the 6th and 7th digits when an area code is provided. Punctuation and spaces are ignored. Anything that does not then have exactly 7 or 10 digits, including numbers that start with the country code 1, is assigned NA by default, but can be assigned a chosen value with the "invalid" argument.
#'
#' @param phone character vector of phone numbers to be standardized
#' @param invalid the value given to anything that does not look like a phone number, NA by default
#'
#' @return a character vector the same length as phone, with phone numbers in a ###-#### or ###-###-#### format
#' @export
#'
#' @examples
#' # clean up US phone numbers
#' # based on
#' # https://stackoverflow.com/questions/34616466/formatting-phone-numbers-in-r
#' phone <- c("(123)-456-7890", "1234567890", "456890", "456-7890")
#' phone_it_in(phone)
#' phone_it_in(phone, invalid = 'Not a phone number')
#'
#' # other common ways to write the same number
#' phone_it_in(c("(123) 456-7890", "123.456.7890", " 123 456 7890 "))
#'
#' # clean a column in a data frame
#' data.frame(contact = c('a', 'b'), phone = c("(123) 456-7890", "n/a")) |>
#'   dplyr::mutate(phone_clean = phone_it_in(phone))
phone_it_in <- function(phone, invalid = NA)
{
  phone <- gsub("[[:punct:][:space:]]", "", phone) # remove punctuation and whitespace, wherever it is
  phone[!grepl("^(\\d{7}|\\d{10})$", phone)] <- invalid # keep only 7 or 10 digit numbers
  phone <- gsub("^(\\d{3})(\\d{4})$", "\\1-\\2", phone)
  gsub("^(\\d{3})(\\d{3})(\\d{4})$", "\\1-\\2-\\3", phone) # no parentheses
}
