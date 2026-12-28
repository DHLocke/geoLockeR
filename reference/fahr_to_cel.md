# convert Fahrenheit to Celsius

convert Fahrenheit to Celsius

## Usage

``` r
fahr_to_cel(fahr)
```

## Arguments

- fahr:

  number or vector of degrees Fahrenheit

## Value

the degrees Celsius

## See also

[`cel_to_fahr()`](https://dhlocke.github.io/geoLockeR/reference/cel_to_fahr.md)
for the opposite conversion

## Examples

``` r
fahr_to_cel(32)  # 0
#> [1] 0
fahr_to_cel(212)  # 100
#> [1] 100
fahr_to_cel(-40)  # -40
#> [1] -40

# vectors and data frame columns work too
fahr_to_cel(c(32, 212))
#> [1]   0 100
data.frame(city = c('Baltimore', 'Burlington'), high_f = c(88, 81)) |>
  dplyr::mutate(high_c = fahr_to_cel(high_f))
#>         city high_f   high_c
#> 1  Baltimore     88 31.11111
#> 2 Burlington     81 27.22222
```
