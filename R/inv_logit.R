#' inverse logit function
#'
#' @description
#' Converts log odds to proportions, exp(x) / (1 + exp(x)).
#'
#' @param x the number or vector to be converted, on the logit (log odds) scale
#' @return the inverse logit of x, a proportion between 0 and 1. Missing values stay missing.
#' @export
#'
#' @seealso [logit()] for converting proportions to log odds
#'
#' @examples
#' # a probability of 0.5 has even odds, so its logit is 0
#' logit(0.5)
#' logit(c(0, 0.25, 0.5, 0.75, 1)) # 0 and 1 become -Inf and Inf
#'
#' # inv_logit() reverses logit()
#' inv_logit(0)
#' inv_logit(logit(0.2))
#'
#' # look-up table of probabilities, odds, and logits
#' look_up_probs <-
#'   tibble::tibble(probs = seq(0, 1, .01)) |>
#'   dplyr::mutate(  odds = round((probs / (1 - probs)), 2)
#'                 , `logit(p)` = logit(probs)
#'                 , inv_logit = inv_logit(`logit(p)`)
#'                 , log_odds = log(odds)
#'                 )
#' look_up_probs |> dplyr::filter(odds == 1)
#' look_up_probs |> dplyr::filter(probs == .5)
#' look_up_probs |> dplyr::filter(probs == 1)
#' look_up_probs |> dplyr::slice(1:11)
#'
#' # turn logistic regression coefficients into a predicted probability
#' fit <- glm(am ~ mpg, data = mtcars, family = binomial)
#' inv_logit(sum(coef(fit) * c(1, 25))) # chance of a manual transmission at 25 mpg
inv_logit <- function(x){
  # plogis() is the inverse logit, and unlike exp(x) / (1 + exp(x)) it does not
  # overflow to NaN when x is large
  stats::plogis(x)
  }
