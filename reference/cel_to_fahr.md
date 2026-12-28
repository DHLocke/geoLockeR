# convert Celsius to Fahrenheit

convert Celsius to Fahrenheit

## Usage

``` r
cel_to_fahr(celsius)
```

## Arguments

- celsius:

  number or vector of degrees Celsius

## Value

the degrees Fahrenheit

## See also

[`fahr_to_cel()`](https://dhlocke.github.io/geoLockeR/reference/fahr_to_cel.md)
for the opposite conversion

## Examples

``` r
cel_to_fahr(0)  # 32
#> [1] 32
cel_to_fahr(100)  # 212
#> [1] 212
cel_to_fahr(-40)  # -40
#> [1] -40

# vectors and data frame columns work too
cel_to_fahr(c(0, 100))
#> [1]  32 212
data.frame(city = c('Baltimore', 'Burlington'), high_c = c(31, 27)) |>
  dplyr::mutate(high_f = cel_to_fahr(high_c))
#>         city high_c high_f
#> 1  Baltimore     31   87.8
#> 2 Burlington     27   80.6
```
