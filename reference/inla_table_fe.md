# Table of fixed effects from model fit with INLA::inla

Table of fixed effects from model fit with INLA::inla

## Usage

``` r
inla_table_fe(inla_model, exponentiate = FALSE)
```

## Arguments

- inla_model:

  a model fit with INLA::inla()

- exponentiate:

  exponentiate the estimates? Use TRUE for odds ratios from models with
  a logit link, or rate ratios from models with a log link.

## Value

a tibble of fixed effects derived from a model fit with INLA::inla().
Columns include the predictor variable (Predictors), median posterior
estimate (median), and 95% Credible Interval, the Bayesian analog to 95%
Confidence Intervals denoted with "lower" and "upper".

## See also

[`see_inla()`](https://dhlocke.github.io/geoLockeR/reference/see_inla.md)
for identifying INLA model objects in memory and
[`inla_plot_fe()`](https://dhlocke.github.io/geoLockeR/reference/inla_plot_fe.md)
ggplot graphs of fixed effects from INLA objects

## Examples

``` r
if (FALSE) { # requireNamespace("INLA", quietly = TRUE)
mtcars <- mtcars |> as.data.frame()         # get data
m1 <- INLA::inla(mpg ~ 1   , data = mtcars) # fit an intercept-only model
m2 <- INLA::inla(mpg ~ disp, data = mtcars) # fit another model
inla_table_fe(m1)
inla_table_fe(m2)

# odds ratios from a logistic regression
m3 <- INLA::inla(am ~ mpg, data = mtcars, family = 'binomial', Ntrials = 1)
inla_table_fe(m3, exponentiate = TRUE)

# great when used in conjunction with `see_inla()`
# extract fixed effects from INLA models in memory
geoLockeR::see_inla() |> mget() |> purrr::map(inla_table_fe)

# bind together for custom graphing or export
see_inla() |> mget() |> purrr::map_dfr(inla_table_fe, .id = 'model')
}
```
