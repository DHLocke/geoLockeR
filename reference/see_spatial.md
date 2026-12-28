# get spatial (sf, sp, raster, terra, stars) objects in memory as character vector

Like see_sf() but includes sp (points, lines, polygons, pixels, and
grids), raster (layers, stacks, and bricks), terra (SpatRaster and
SpatVector), and stars types, too.

## Usage

``` r
see_spatial(env = rlang::caller_env())
```

## Arguments

- env:

  the environment to search, by default the one see_spatial() is called
  from

## Value

a character vector

## See also

[`see_sf()`](https://dhlocke.github.io/geoLockeR/reference/see_sf.md) is
like see_spatial but only returns sf objects,
[`see_crs()`](https://dhlocke.github.io/geoLockeR/reference/see_crs.md)
reports the coordinate reference system, it follows see_sf and
see_spatial nicely

## Examples

``` r
# These examples only work when copy/pasted into the console since they refer to your environment
see_spatial()            # nothing
#> character(0)
library(spData)          # load a few datasets from the spData package
data(alaska)             # sf data
data(house)              # sp data
elev_file <- system.file("raster/elev.tif", package = "spData")
if (requireNamespace("raster", quietly = TRUE)) {
  elev <- raster::raster(elev_file)       # RasterLayer data
  elev_stack <- raster::stack(elev, elev) # RasterStack data
}
if (requireNamespace("terra", quietly = TRUE)) {
  elev_terra <- terra::rast(elev_file)    # SpatRaster data, from terra
}
if (requireNamespace("stars", quietly = TRUE)) {
  elev_stars <- stars::read_stars(elev_file) # stars data
}
see_spatial()            # returns alaska, elev, elev_stack, elev_stars, elev_terra, house
#> [1] "alaska"     "elev"       "elev_stack" "elev_stars" "elev_terra"
#> [6] "house"     
see_sf()                 # character string of sf objects, only alaska here
#> [1] "alaska"
```
