# replace many patterns in a string at once

This function does what stringr::str_replace_all() does, but accepts
many from and to replacements at once, each written as an argument.

## Usage

``` r
str_replace_many(string, ...)
```

## Arguments

- string:

  the vector or data frame column to apply find/replacements upon

- ...:

  replacements, each written as "pattern" = "replacement". Every one
  needs a name, and every replacement must be a single string.

## Value

a character vector the same length as string, with all replacements
made. With no replacements, string is returned unchanged.

## Details

Patterns are regular expressions, so special characters such as . and (
need escaping, as in "\\.". Replacements are made in the order given, so
a later pattern also applies to the result of an earlier one.

Thanks Josiah Parry @josiahparry originally posted here
https://gist.github.com/JosiahParry/7d953f4af6848e7012566f7abfc63473

## Examples

``` r
str_replace_many("del hello wor!d", "del " = "", "!" = "l")
#> [1] "hello world"

# clean a data frame column
data.frame(street = c('Main St.', 'Park Ave.')) |>
  dplyr::mutate(street = str_replace_many(street, "St\\." = "Street", "Ave\\." = "Avenue"))
#>        street
#> 1 Main Street
#> 2 Park Avenue

# splice in replacements that are stored in a list or named vector
fixes <- c("colour" = "color", "grey" = "gray")
str_replace_many("colour me grey", !!!fixes)
#> [1] "color me gray"
```
