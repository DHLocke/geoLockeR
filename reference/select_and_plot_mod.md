# Pick the best of several models, summarize it, and plot its predictions

Compares two or more models with
[`performance::compare_performance()`](https://easystats.github.io/performance/reference/compare_performance.html),
prints the summary of the best one, and plots its predictions with
[`ggeffects::ggpredict()`](https://strengejacke.github.io/ggeffects/reference/ggpredict.html).

## Usage

``` r
select_and_plot_mod(..., terms = NULL)
```

## Arguments

- ...:

  two or more models, or a list of them

- terms:

  the predictors to plot, as a character vector passed to
  [`ggeffects::ggpredict()`](https://strengejacke.github.io/ggeffects/reference/ggpredict.html).
  The first is the x-axis, the second sets the colors, and the third
  makes panels. If not supplied, the first two predictors in the best
  model are used, see Default terms below.

## Value

a ggplot graph of the best model's predictions. The name of the best
model is reported as a message, and its summary is printed.

## Details

The best model has the highest overall score across all the fit measures
that compare_performance() calculates, which is not always the model
with the lowest AIC.

Terms must be in the best model, so when the models have different
predictors, choose terms they share. Terms can include the levels or
values to plot, such as "wt \[2, 3, 4\]", which ggpredict() explains.

## Default terms

When terms is not supplied, the plot shows the first two predictors in
the best model, in the order they appear in its formula. The first is
the x-axis and the second sets the colors. For example, if
`mpg ~ wt + cyl + hp` is the best model, wt is the x-axis and there is a
color for each cyl.

Predictors that are not plotted, like hp, are held constant by
ggpredict(): numeric variables at their mean, and factors at their
reference level.

If the best model has only one predictor, that one is plotted. If it has
none, like `mpg ~ 1`, there is an error because there is nothing to
plot.

## See also

[`inla_compare()`](https://dhlocke.github.io/geoLockeR/reference/inla_compare.md)
for comparing models fit with INLA

## Examples

``` r
if (requireNamespace('performance', quietly = TRUE) &&
    requireNamespace('ggeffects', quietly = TRUE)) {
  cars <- mtcars |> dplyr::mutate(cyl = factor(cyl))
  m1 <- lm(mpg ~ wt            , data = cars)
  m2 <- lm(mpg ~ wt + cyl      , data = cars)
  m3 <- lm(mpg ~ wt + cyl + hp , data = cars)

  # terms not supplied, so the first two predictors in the best model: wt and cyl
  select_and_plot_mod(m1, m2, m3)

  # choose what to plot
  select_and_plot_mod(m2, m3, terms = c('cyl', 'wt'))
}
#> Best of 3 models: m3
#> 
#> Call:
#> lm(formula = mpg ~ wt + cyl + hp, data = cars)
#> 
#> Residuals:
#>     Min      1Q  Median      3Q     Max 
#> -4.2612 -1.0320 -0.3210  0.9281  5.3947 
#> 
#> Coefficients:
#>             Estimate Std. Error t value Pr(>|t|)    
#> (Intercept) 35.84600    2.04102  17.563 2.67e-16 ***
#> wt          -3.18140    0.71960  -4.421 0.000144 ***
#> cyl6        -3.35902    1.40167  -2.396 0.023747 *  
#> cyl8        -3.18588    2.17048  -1.468 0.153705    
#> hp          -0.02312    0.01195  -1.934 0.063613 .  
#> ---
#> Signif. codes:  0 ‘***’ 0.001 ‘**’ 0.01 ‘*’ 0.05 ‘.’ 0.1 ‘ ’ 1
#> 
#> Residual standard error: 2.44 on 27 degrees of freedom
#> Multiple R-squared:  0.8572, Adjusted R-squared:  0.8361 
#> F-statistic: 40.53 on 4 and 27 DF,  p-value: 4.869e-11
#> 
#> Best of 2 models: m3
#> 
#> Call:
#> lm(formula = mpg ~ wt + cyl + hp, data = cars)
#> 
#> Residuals:
#>     Min      1Q  Median      3Q     Max 
#> -4.2612 -1.0320 -0.3210  0.9281  5.3947 
#> 
#> Coefficients:
#>             Estimate Std. Error t value Pr(>|t|)    
#> (Intercept) 35.84600    2.04102  17.563 2.67e-16 ***
#> wt          -3.18140    0.71960  -4.421 0.000144 ***
#> cyl6        -3.35902    1.40167  -2.396 0.023747 *  
#> cyl8        -3.18588    2.17048  -1.468 0.153705    
#> hp          -0.02312    0.01195  -1.934 0.063613 .  
#> ---
#> Signif. codes:  0 ‘***’ 0.001 ‘**’ 0.01 ‘*’ 0.05 ‘.’ 0.1 ‘ ’ 1
#> 
#> Residual standard error: 2.44 on 27 degrees of freedom
#> Multiple R-squared:  0.8572, Adjusted R-squared:  0.8361 
#> F-statistic: 40.53 on 4 and 27 DF,  p-value: 4.869e-11
#> 
#> Ignoring unknown labels:
#> • linetype : "wt"
#> • shape : "wt"
```
