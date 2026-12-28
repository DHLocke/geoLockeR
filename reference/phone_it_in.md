# clean up US phone numbers

Standardize 7 and 10 digit numbers to have consistent formatting without
parentheses, with dashes between the 3rd and 4th digits and between the
6th and 7th digits when an area code is provided. Punctuation and spaces
are ignored. Anything that does not then have exactly 7 or 10 digits,
including numbers that start with the country code 1, is assigned NA by
default, but can be assigned a chosen value with the "invalid" argument.

## Usage

``` r
phone_it_in(phone, invalid = NA)
```

## Arguments

- phone:

  character vector of phone numbers to be standardized

- invalid:

  the value given to anything that does not look like a phone number, NA
  by default

## Value

a character vector the same length as phone, with phone numbers in a
\###-#### or \###-###-#### format

## Examples

``` r
# clean up US phone numbers
# based on
# https://stackoverflow.com/questions/34616466/formatting-phone-numbers-in-r
phone <- c("(123)-456-7890", "1234567890", "456890", "456-7890")
phone_it_in(phone)
#> [1] "123-456-7890" "123-456-7890" NA             "456-7890"    
phone_it_in(phone, invalid = 'Not a phone number')
#> [1] "123-456-7890"       "123-456-7890"       "Not a phone number"
#> [4] "456-7890"          

# other common ways to write the same number
phone_it_in(c("(123) 456-7890", "123.456.7890", " 123 456 7890 "))
#> [1] "123-456-7890" "123-456-7890" "123-456-7890"

# clean a column in a data frame
data.frame(contact = c('a', 'b'), phone = c("(123) 456-7890", "n/a")) |>
  dplyr::mutate(phone_clean = phone_it_in(phone))
#>   contact          phone  phone_clean
#> 1       a (123) 456-7890 123-456-7890
#> 2       b            n/a         <NA>
```
