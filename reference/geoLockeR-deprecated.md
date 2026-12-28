# Deprecated functions in geoLockeR

These functions were renamed. The old names still work, but give a
warning that points to the new name. Please use the new names in new
code.

|  |  |
|----|----|
| Old name | New name |
| `get_inla()` | [`see_inla()`](https://dhlocke.github.io/geoLockeR/reference/see_inla.md) |
| `get_crs()` | [`see_crs()`](https://dhlocke.github.io/geoLockeR/reference/see_crs.md) |
| `to_cel()` | [`fahr_to_cel()`](https://dhlocke.github.io/geoLockeR/reference/fahr_to_cel.md) |
| `to_fahr()` | [`cel_to_fahr()`](https://dhlocke.github.io/geoLockeR/reference/cel_to_fahr.md) |

## Usage

``` r
get_inla(env = rlang::caller_env())

get_crs(env = rlang::caller_env(), sf_or_all = c("all", "sf"))

to_cel(fahr)

to_fahr(celsius)
```

## Arguments

- env, sf_or_all:

  see
  [`see_inla()`](https://dhlocke.github.io/geoLockeR/reference/see_inla.md)
  and
  [`see_crs()`](https://dhlocke.github.io/geoLockeR/reference/see_crs.md)

- fahr:

  degrees Fahrenheit, see
  [`fahr_to_cel()`](https://dhlocke.github.io/geoLockeR/reference/fahr_to_cel.md)

- celsius:

  degrees Celsius, see
  [`cel_to_fahr()`](https://dhlocke.github.io/geoLockeR/reference/cel_to_fahr.md)

## Value

the same as the function that replaces it
