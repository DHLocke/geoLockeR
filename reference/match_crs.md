# Put several layers in the same coordinate reference system (CRS)

This is `st_transform(layer, st_crs(to))` for many layers at once. It
also reports what changed, and stops when a layer has no CRS.

To match everything in memory to one layer, pipe in
[`see_sf()`](https://dhlocke.github.io/geoLockeR/reference/see_sf.md) or
[`see_spatial()`](https://dhlocke.github.io/geoLockeR/reference/see_spatial.md):
`see_sf() |> match_crs(to = us_states)`.

## Usage

``` r
match_crs(..., to)
```

## Arguments

- ...:

  one or more sf layers, a list that contains sf layers, or a character
  vector of their names, like the one
  [`see_sf()`](https://dhlocke.github.io/geoLockeR/reference/see_sf.md)
  and
  [`see_spatial()`](https://dhlocke.github.io/geoLockeR/reference/see_spatial.md)
  return. These can be combined.

- to:

  the CRS to match: a layer that already has it, or anything
  [`sf::st_crs()`](https://r-spatial.github.io/sf/reference/st_crs.html)
  accepts, such as the EPSG code 5070. A raster from raster, terra, or
  stars works here too.

## Value

a named list of the layers, in the order supplied, all in the CRS of to.
The original objects are not changed. When layers are supplied by name,
the to layer is left out.

## Details

With the us_states, alaska, and hawaii layers from
[`library(spData)`](https://jakubnowosad.com/spData/), these two lines
give the same result for one layer:

    sf::st_transform(alaska, sf::st_crs(us_states))
    match_crs(alaska, to = us_states)$alaska

For several layers, match_crs() replaces repeating that line for each
one:

    alaska_matched <- sf::st_transform(alaska, sf::st_crs(us_states))
    hawaii_matched <- sf::st_transform(hawaii, sf::st_crs(us_states))

    layers <- match_crs(alaska, hawaii, to = us_states)

When layers are supplied by name, as they are when piping from see_sf()
or see_spatial():

- the to layer is left out, because it is the one being matched

- only layers in memory are found. Datasets from a package, like alaska
  after [`library(spData)`](https://jakubnowosad.com/spData/), are not
  in memory until they are loaded with `data(alaska)`.

Anything in a list, or found by see_spatial(), that is not an sf layer
is skipped and reported.

Layers that already match are returned as they are. A layer without a
CRS cannot be transformed, so there is an error naming it. If you know
what its CRS is, set it first with
[`sf::st_set_crs()`](https://r-spatial.github.io/sf/reference/st_crs.html).

Rasters can be matched to, but not transformed, because reprojecting a
raster changes its cell values. Use terra::project() or stars::st_warp()
for that.

## See also

[`see_sf()`](https://dhlocke.github.io/geoLockeR/reference/see_sf.md)
and
[`see_spatial()`](https://dhlocke.github.io/geoLockeR/reference/see_spatial.md)
to find the layers in memory,
[`see_crs()`](https://dhlocke.github.io/geoLockeR/reference/see_crs.md)
to see the CRS of every layer in memory, and
[`sf::st_transform()`](https://r-spatial.github.io/sf/reference/st_transform.html),
which does the work

## Examples

``` r
library(spData) # us_states, alaska, and hawaii each have a different CRS
#> To access larger datasets in this package, install the spDataLarge
#> package with: `install.packages('spDataLarge',
#> repos='https://nowosad.github.io/drat/', type='source')`

layers <- match_crs(us_states, alaska, hawaii, to = 5070)
#> Matching to NAD83 / Conus Albers (EPSG:5070)
#> • us_states: transformed from NAD83 (EPSG:4269)
#> • alaska: transformed from NAD83(NSRS2007) / Alaska Albers (EPSG:3467)
#> • hawaii: transformed from an unnamed CRS
names(layers)
#> [1] "us_states" "alaska"    "hawaii"   
layers$alaska
#> Simple feature collection with 1 feature and 6 fields
#> Geometry type: MULTIPOLYGON
#> Dimension:     XY
#> Bounding box:  xmin: -5445563 ymin: 3926851 xmax: -2203621 ymax: 6202538
#> Projected CRS: NAD83 / Conus Albers
#>   GEOID   NAME REGION           AREA total_pop_10 total_pop_15
#> 1    02 Alaska   West 1718925 [km^2]       691189       733375
#>                         geometry
#> 1 MULTIPOLYGON (((-5218493 55...

# match to another layer instead of a code
layers <- match_crs(alaska, hawaii, to = us_states)
#> Matching to NAD83 (EPSG:4269)
#> • alaska: transformed from NAD83(NSRS2007) / Alaska Albers (EPSG:3467)
#> • hawaii: transformed from an unnamed CRS

# the same as st_transform() with st_crs()
identical(
    layers$alaska
  , sf::st_transform(alaska, sf::st_crs(us_states))
)
#> [1] TRUE

# a list of layers works too
layers <- match_crs(layers, to = 5070)
#> Matching to NAD83 / Conus Albers (EPSG:5070)
#> • alaska: transformed from NAD83 (EPSG:4269)
#> • hawaii: transformed from NAD83 (EPSG:4269)

# match every other sf layer in memory to us_states
# local() keeps your own layers out of this example, leave it off in your work
local({
  data(us_states, alaska, hawaii, package = 'spData', envir = environment())
  layers <- see_sf() |> match_crs(to = us_states)
  names(layers) # alaska and hawaii, without us_states
})
#> Matching to NAD83 (EPSG:4269)
#> • alaska: transformed from NAD83(NSRS2007) / Alaska Albers (EPSG:3467)
#> • hawaii: transformed from an unnamed CRS
#> [1] "alaska" "hawaii"

# in your work, load your layers first, such as with data(alaska) or sf::st_read()
# see_sf() |> match_crs(to = us_states)

# to replace your originals with the matched layers, add list2env()
# see_sf() |> match_crs(to = us_states) |> list2env(globalenv())
```
