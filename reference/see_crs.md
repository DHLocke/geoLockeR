# get the coordinate reference system (CRS) for spatial objects in memory

get the coordinate reference system (CRS) for spatial objects in memory

## Usage

``` r
see_crs(env = rlang::caller_env(), sf_or_all = c("all", "sf"))
```

## Arguments

- env:

  the environment to search, by default the one see_crs() is called from

- sf_or_all:

  "all" (default) reports every type found by
  [`see_spatial()`](https://dhlocke.github.io/geoLockeR/reference/see_spatial.md),
  "sf" reports sf objects only

## Value

a tibble with one row per object: its name (sf_dataset), epsg code, the
CRS as input, and Wkt

## See also

[`see_sf()`](https://dhlocke.github.io/geoLockeR/reference/see_sf.md),
[`see_spatial()`](https://dhlocke.github.io/geoLockeR/reference/see_spatial.md)

## Examples

``` r
library(sf)
#> Linking to GEOS 3.14.1, GDAL 3.12.2, PROJ 9.7.1; sf_use_s2() is TRUE
library(spData) # package of spatial data, see also 'spDataLarge'
data(alaska)
data(nz)
data(urban_agglomerations)
see_crs()
#> # A tibble: 3 × 4
#>   sf_dataset            epsg input     Wkt                                      
#>   <chr>                <int> <chr>     <chr>                                    
#> 1 alaska                3467 EPSG:3467 "PROJCS[\"NAD83(NSRS2007) / Alaska Alber…
#> 2 nz                    2193 EPSG:2193 "PROJCRS[\"NZGD2000 / New Zealand Transv…
#> 3 urban_agglomerations  4326 EPSG:4326 "GEOGCS[\"WGS 84\",\n    DATUM[\"WGS_198…
see_crs(sf_or_all = "sf")
#> # A tibble: 3 × 4
#>   sf_dataset            epsg input     Wkt                                      
#>   <chr>                <int> <chr>     <chr>                                    
#> 1 alaska                3467 EPSG:3467 "PROJCS[\"NAD83(NSRS2007) / Alaska Alber…
#> 2 nz                    2193 EPSG:2193 "PROJCRS[\"NZGD2000 / New Zealand Transv…
#> 3 urban_agglomerations  4326 EPSG:4326 "GEOGCS[\"WGS 84\",\n    DATUM[\"WGS_198…
```
