# Compare models fit with INLA::inla in one ranked table

Puts the WAIC, DIC, and log marginal likelihood of several INLA models
side by side, best model first. Lower WAIC and DIC are better; higher
log marginal likelihood is better.

INLA only calculates WAIC and DIC when asked, so fit models with
`control.compute = list(dic = TRUE, waic = TRUE)` to compare on those.

## Usage

``` r
inla_compare(..., rank_by = NULL)
```

## Arguments

- ...:

  models fit with INLA::inla(), or a named list of them such as
  `see_inla() |> mget()`

- rank_by:

  the criterion used for ranking: "waic", "dic", or "mlik". By default,
  the first of these that is available for every model.

## Value

a tibble with one row per model, best first. Columns are the model name
(model), its rank (rank), the difference from the best model on the
ranking criterion (delta, zero for the best model and larger for worse
ones), WAIC and its effective number of parameters (waic, waic_p_eff),
DIC and its effective number of parameters (dic, dic_p_eff), and the log
marginal likelihood (mlik). Values that INLA did not calculate are NA.

## Details

Models are only comparable when they are fit to the same observations,
so there is a warning when the number of observations differs. The
marginal likelihood is sensitive to the choice of priors.

## See also

[`see_inla()`](https://dhlocke.github.io/geoLockeR/reference/see_inla.md)
for identifying INLA model objects in memory,
[`inla_table_fe()`](https://dhlocke.github.io/geoLockeR/reference/inla_table_fe.md)
for tables of fixed effects, and
[`inla_table_hyper()`](https://dhlocke.github.io/geoLockeR/reference/inla_table_hyper.md)
for tables of hyperparameters

## Examples

``` r
if (requireNamespace('INLA', quietly = TRUE)) {
  compute <- list(dic = TRUE, waic = TRUE)
  m1 <- INLA::inla(mpg ~ 1   , data = mtcars, control.compute = compute)
  m2 <- INLA::inla(mpg ~ disp, data = mtcars, control.compute = compute)

  inla_compare(m1, m2)
  inla_compare(m1, m2, rank_by = 'dic')

  # a named list works too
  inla_compare(list(intercept_only = m1, displacement = m2))
}

# compare every INLA model in memory, copy/paste this into the console
# see_inla() |> mget() |> inla_compare()
```
