# Plot fixed effects from model fit with INLA::inla

Plot fixed effects from model fit with INLA::inla

## Usage

``` r
inla_plot_fe(inla_model, exponentiate = FALSE)
```

## Arguments

- inla_model:

  a model fit with INLA::inla()

- exponentiate:

  exponentiate the estimates? Use TRUE for odds ratios from models with
  a logit link, or rate ratios from models with a log link. The
  reference line moves from 0 to 1, and the axis uses a log scale.

## Value

a ggplot graph of fixed effects derived from a model fit with
INLA::inla(). Dots are medians, error bars are 95% Credible Interval,
the Bayesian analog to 95% Confidence Intervals.

## See also

[`see_inla()`](https://dhlocke.github.io/geoLockeR/reference/see_inla.md)
for identifying INLA model objects in memory and
[`inla_table_fe()`](https://dhlocke.github.io/geoLockeR/reference/inla_table_fe.md)
for extracting tables of fixed effects from INLA objects

## Examples

``` r
if (FALSE) { # requireNamespace("INLA", quietly = TRUE)
mtcars <- mtcars |> as.data.frame()         # get data
m1 <- INLA::inla(mpg ~ 1   , data = mtcars) # fit an intercept-only model
m2 <- INLA::inla(mpg ~ disp, data = mtcars) # fit another model
inla_plot_fe(m1)                            # fixed effects, m1
inla_plot_fe(m2)                            # fixed effects, m2

# odds ratios from a logistic regression
m3 <- INLA::inla(am ~ mpg, data = mtcars, family = 'binomial', Ntrials = 1)
inla_plot_fe(m3, exponentiate = TRUE)

# great when used in conjunction with [see_inla()]
# extract fixed effects from INLA models in memory
geoLockeR::see_inla() |> mget() |> purrr::map(inla_plot_fe)

# bind together for custom graphing or export
see_inla() |> mget() |> purrr::map_dfr(inla_table_fe, .id = 'model')
see_inla() |> mget() |> purrr::map_dfr(inla_table_fe, .id = 'model') |>
  ggplot2::ggplot(ggplot2::aes(median, Predictors, color = model)) +
  ggplot2::geom_point(position = ggplot2::position_dodge(width = .5)) +
  ggplot2::geom_errorbar(ggplot2::aes(xmin = lower, xmax = upper), width = .5
  , orientation = 'y', position = ggplot2::position_dodge(width = .5)) +
  NULL

# graph multiple models' fixed effects
see_inla() |> mget() |> purrr::map(inla_plot_fe)
}
```
