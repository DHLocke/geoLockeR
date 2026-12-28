# run any simple features function in parallel

Splits an sf object into pieces, runs an sf function on each piece on
its own core, and puts the results back together in the original order.
This speeds up larger processing tasks, such as overlays with
st_intersection().

## Usage

``` r
st_parallel(sf_df, sf_func, n_cores, ...)
```

## Arguments

- sf_df:

  simple features data frame. This is the input sf object.

- sf_func:

  the sf function you wish to perform

- n_cores:

  the number of cores to use, see parallel::detectCores() for how many
  you have

- ...:

  other arguments passed on to sf_func

## Value

the combined result of applying sf_func to each piece of sf_df

## Details

The result can be an sf object or data frame, a geometry column (sfc), a
matrix (such as from st_distance()), or a list (such as from
st_intersects()). For geometry columns, sf_func is run once more on the
combined pieces, so that functions like st_union() return a single
geometry.

Each piece is processed separately, so avoid functions that compare the
rows of sf_df with each other. Starting the extra cores takes time, so
small jobs can be slower than without st_parallel().

This uses forking, which Windows does not support. On Windows use
`n_cores = 1`.

Thanks Phil Donovan @philip_donovan, originally posted here
https://www.spatialanalytics.co.nz/post/2018/04/01/fixing-st-par/

## Examples

``` r
library(sf)
library(spData)
data(us_states)
us_states |> plot()


# make points within states
# make a bounding box
us_states_union <-
  us_states |>
  dplyr::group_by() |>
  dplyr::summarise()

# make points inside polygon
sample_size <- 1e4
us_points <-
  sf::st_sample(us_states_union, size = sample_size) |>
  sf::st_as_sf() |>
  tibble::rowid_to_column(var = 'id')
#> Warning: coordinate ranges not computed along great circles; install package lwgeom to get rid of this warning

# spatially join the points to the original polygons with sf::st_intersection
# withOUT parallelization
start.time <- Sys.time()
intersect_serial <-
  us_points |>
   st_intersection(us_states)
#> Warning: attribute variables are assumed to be spatially constant throughout all geometries
end.time <- Sys.time()
end.time - start.time # elapsed time, in serial
#> Time difference of 13.62406 secs

# now WITH parallelization, but first how many cores are available?
parallel::detectCores()  # n_cores needs to be less than this number
#> [1] 4
n_cores <- if (.Platform$OS.type == 'windows') 1 else 2 # Windows can only use 1
start.time <- Sys.time()
intersect_parallel <-
  us_points |>
  st_parallel(
      sf_func = st_intersection
    , n_cores = n_cores
    , us_states
  )
end.time <- Sys.time()
end.time - start.time # elapsed time, in parallel, usually faster (about as fast as there are cores)
#> Time difference of 7.963827 secs

# distances come back as a matrix, one row per point
us_points[1:10, ] |>
  st_parallel(st_distance, n_cores = n_cores, us_states[1:3, ])
#> Units: [m]
#>            [,1]       [,2]       [,3]
#>  [1,]  157541.4 1761884.01 1175808.30
#>  [2,] 1603507.3 1490254.32  801345.46
#>  [3,] 1342792.8 1444737.20  704924.90
#>  [4,] 1809875.0   98275.67  315895.42
#>  [5,]  612371.0 2333802.68 1664347.44
#>  [6,] 2429391.9       0.00  649908.27
#>  [7,] 3076933.2  882433.16 1145030.70
#>  [8,] 1254028.6  694693.53   48887.33
#>  [9,] 2280386.2  303276.71  372628.68
#> [10,] 1565732.0 1081171.97  429716.97
```
