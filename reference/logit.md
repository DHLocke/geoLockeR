# logit function

Converts proportions to log odds, log(p / (1 - p)).

## Usage

``` r
logit(p)
```

## Arguments

- p:

  proportion, or vector of proportions, between 0 and 1 to be converted

## Value

the logit (log odds) of p. 0 returns -Inf, 1 returns Inf, and missing
values stay missing. Values outside 0 to 1 are an error.

## See also

[`inv_logit()`](https://dhlocke.github.io/geoLockeR/reference/inv_logit.md)
for converting back to proportions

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
```
