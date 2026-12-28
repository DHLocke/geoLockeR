# Not in, the opposite of %in%

Tests which elements of one vector are missing from another. It is the
complement of `%in%`, and works like dplyr::anti_join() but for vectors
instead of data frames.

## Usage

``` r
x %nin% table
```

## Arguments

- x:

  vector of values to look for

- table:

  vector of values to look in

## Value

a logical vector the same length as x: TRUE where the element is not in
table, and FALSE where it is. Use it inside `[` or dplyr::filter() to
keep the elements that are not in table.

## Examples

``` r
vowels <- c('A', 'E', 'I', 'O', 'U')
LETTERS %nin% vowels                         # TRUE for each consonant
#>  [1] FALSE  TRUE  TRUE  TRUE FALSE  TRUE  TRUE  TRUE FALSE  TRUE  TRUE  TRUE
#> [13]  TRUE  TRUE FALSE  TRUE  TRUE  TRUE  TRUE  TRUE FALSE  TRUE  TRUE  TRUE
#> [25]  TRUE  TRUE
(consonants <- LETTERS[LETTERS %nin% vowels]) # the consonants themselves
#>  [1] "B" "C" "D" "F" "G" "H" "J" "K" "L" "M" "N" "P" "Q" "R" "S" "T" "V" "W" "X"
#> [20] "Y" "Z"

# drop rows from a data frame
# warpbreaks has tension values of L, M, and H
tension_to_drop <- c('L', 'M')
warpbreaks |> dplyr::filter(tension %nin% tension_to_drop)
#>    breaks wool tension
#> 1      36    A       H
#> 2      21    A       H
#> 3      24    A       H
#> 4      18    A       H
#> 5      10    A       H
#> 6      43    A       H
#> 7      28    A       H
#> 8      15    A       H
#> 9      26    A       H
#> 10     20    B       H
#> 11     21    B       H
#> 12     24    B       H
#> 13     17    B       H
#> 14     13    B       H
#> 15     15    B       H
#> 16     15    B       H
#> 17     16    B       H
#> 18     28    B       H

# missing values are matched like any other value, as they are with %in%
c(1, NA) %nin% c(1, 2)
#> [1] FALSE  TRUE
c(1, NA) %nin% c(1, NA)
#> [1] FALSE FALSE
```
