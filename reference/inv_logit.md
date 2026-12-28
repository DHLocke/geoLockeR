# inverse logit function

Converts log odds to proportions, exp(x) / (1 + exp(x)).

## Usage

``` r
inv_logit(x)
```

## Arguments

- x:

  the number or vector to be converted, on the logit (log odds) scale

## Value

the inverse logit of x, a proportion between 0 and 1. Missing values
stay missing.

## See also

[`logit()`](https://dhlocke.github.io/geoLockeR/reference/logit.md) for
converting proportions to log odds

## Examples

``` r
# a probability of 0.5 has even odds, so its logit is 0
logit(0.5)
#> [1] 0
logit(c(0, 0.25, 0.5, 0.75, 1)) # 0 and 1 become -Inf and Inf
#> [1]      -Inf -1.098612  0.000000  1.098612       Inf

# inv_logit() reverses logit()
inv_logit(0)
#> [1] 0.5
inv_logit(logit(0.2))
#> [1] 0.2

# look-up table of probabilities, odds, and logits
look_up_probs <-
  tibble::tibble(probs = seq(0, 1, .01)) |>
  dplyr::mutate(  odds = round((probs / (1 - probs)), 2)
                , `logit(p)` = logit(probs)
                , inv_logit = inv_logit(`logit(p)`)
                , log_odds = log(odds)
                )
look_up_probs |> dplyr::filter(odds == 1)
#> # A tibble: 1 × 5
#>   probs  odds `logit(p)` inv_logit log_odds
#>   <dbl> <dbl>      <dbl>     <dbl>    <dbl>
#> 1   0.5     1          0       0.5        0
look_up_probs |> dplyr::filter(probs == .5)
#> # A tibble: 1 × 5
#>   probs  odds `logit(p)` inv_logit log_odds
#>   <dbl> <dbl>      <dbl>     <dbl>    <dbl>
#> 1   0.5     1          0       0.5        0
look_up_probs |> dplyr::filter(probs == 1)
#> # A tibble: 1 × 5
#>   probs  odds `logit(p)` inv_logit log_odds
#>   <dbl> <dbl>      <dbl>     <dbl>    <dbl>
#> 1     1   Inf        Inf         1      Inf
look_up_probs |> dplyr::slice(1:11)
#> # A tibble: 11 × 5
#>    probs  odds `logit(p)` inv_logit log_odds
#>    <dbl> <dbl>      <dbl>     <dbl>    <dbl>
#>  1  0     0       -Inf         0     -Inf   
#>  2  0.01  0.01      -4.60      0.01    -4.61
#>  3  0.02  0.02      -3.89      0.02    -3.91
#>  4  0.03  0.03      -3.48      0.03    -3.51
#>  5  0.04  0.04      -3.18      0.04    -3.22
#>  6  0.05  0.05      -2.94      0.05    -3.00
#>  7  0.06  0.06      -2.75      0.06    -2.81
#>  8  0.07  0.08      -2.59      0.07    -2.53
#>  9  0.08  0.09      -2.44      0.08    -2.41
#> 10  0.09  0.1       -2.31      0.09    -2.30
#> 11  0.1   0.11      -2.20      0.1     -2.21

# turn logistic regression coefficients into a predicted probability
fit <- glm(am ~ mpg, data = mtcars, family = binomial)
inv_logit(sum(coef(fit) * c(1, 25))) # chance of a manual transmission at 25 mpg
#> [1] 0.7450109
```
