# get names of INLA models in memory as character vector

Lists the models fit with INLA::inla(). Other objects made with INLA,
such as meshes, are left out.

## Usage

``` r
see_inla(env = rlang::caller_env())
```

## Arguments

- env:

  the environment to search, by default the one see_inla() is called
  from

## Value

a character vector of the names of INLA models

## See also

[`inla_plot_fe()`](https://dhlocke.github.io/geoLockeR/reference/inla_plot_fe.md)
for plotting fixed effects and,
[`inla_table_fe()`](https://dhlocke.github.io/geoLockeR/reference/inla_table_fe.md)
for extracting tables of fixed effects from INLA objects

## Examples

``` r
if (FALSE) { # requireNamespace("INLA", quietly = TRUE)
# These examples only work when copy/pasted into the console since they refer to your environment
see_inla()                                   # nothing if you have no INLA objects
mtcars <- mtcars |> as.data.frame()          # get data
m1 <- INLA::inla(mpg ~ 1   , data = mtcars)  # fit an intercept-only model
m2 <- INLA::inla(mpg ~ disp, data = mtcars)  # fit another model
see_inla()                                   # character vector of models
see_inla() |> mget()                         # list of actual models, ripe for map(...)
}
```
