# Table of hyperparameters from model fit with INLA::inla

Like
[`inla_table_fe()`](https://dhlocke.github.io/geoLockeR/reference/inla_table_fe.md),
but for hyperparameters. INLA reports variability as precision (1 /
variance), which is hard to interpret, so precisions are converted to
standard deviations by default.

## Usage

``` r
inla_table_hyper(inla_model, to_sd = TRUE, digits = 3)
```

## Arguments

- inla_model:

  a model fit with INLA::inla()

- to_sd:

  convert precisions to standard deviations? Rows named "Precision for
  ..." become "SD for ...". Other hyperparameters are never changed.

- digits:

  number of decimal places to round to

## Value

a tibble of hyperparameters derived from a model fit with INLA::inla().
Columns include the hyperparameter (Hyperparameters), median posterior
estimate (median), and 95% Credible Interval, the Bayesian analog to 95%
Confidence Intervals denoted with "lower" and "upper". There are no rows
when the model has no hyperparameters.

## Details

A standard deviation is 1 / sqrt(precision). Large precisions are small
standard deviations, so the lower limit of one comes from the upper
limit of the other. Medians and quantiles convert exactly this way;
means do not, which is one reason the median is reported. For structured
effects, such as "rw1" or unscaled "besag" models, this is a conditional
standard deviation and not the overall spread of the effect.

## See also

[`inla_table_fe()`](https://dhlocke.github.io/geoLockeR/reference/inla_table_fe.md)
for tables of fixed effects,
[`inla_compare()`](https://dhlocke.github.io/geoLockeR/reference/inla_compare.md)
for comparing models, and
[`see_inla()`](https://dhlocke.github.io/geoLockeR/reference/see_inla.md)
for identifying INLA model objects in memory

## Examples

``` r
if (requireNamespace('INLA', quietly = TRUE)) {
  # a random intercept for the number of cylinders
  m1 <- INLA::inla(mpg ~ disp + f(cyl, model = 'iid'), data = mtcars)

  inla_table_hyper(m1)                # standard deviations
  inla_table_hyper(m1, to_sd = FALSE) # precisions, as INLA reports them
}
```
