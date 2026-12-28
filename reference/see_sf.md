# get sf objects in memory as character vector

get sf objects in memory as character vector

## Usage

``` r
see_sf(env = rlang::caller_env())
```

## Arguments

- env:

  the environment to search, by default the one see_sf() is called from

## Value

a character vector

## See also

[`see_spatial()`](https://dhlocke.github.io/geoLockeR/reference/see_spatial.md)
a more generalized version of see_sf,
[`see_crs()`](https://dhlocke.github.io/geoLockeR/reference/see_crs.md)
reports the coordinate reference system, it follows see_sf and
see_spatial nicely.

## Examples

``` r
# These examples only work when copy/pasted into the console since they refer to your environment
see_sf()                 # nothing
#> character(0)
library(spData)          # load a few datasets from the spData package
data(alaska)
data(nz)
data(urban_agglomerations)
see_sf()                 # character string of sf objects, alaska, nz, urban_agglomerations
#> [1] "alaska"               "nz"                   "urban_agglomerations"
```
