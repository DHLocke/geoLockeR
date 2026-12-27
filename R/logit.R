#' logit function
#'
#' @description
#' Converts proportions to log odds, log(p / (1 - p)).
#'
#' @param p proportion, or vector of proportions, between 0 and 1 to be converted
#' @return the logit (log odds) of p. 0 returns -Inf, 1 returns Inf, and missing values stay missing. Values outside 0 to 1 are an error.
#' @export
#'
#' @seealso [inv_logit()] for converting back to proportions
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
logit <- function(p){
  # Calculate the logit of a proportion in the range [0,1]
  # copied from boot
  # https://rdrr.io/cran/boot/src/R/bootfuns.q
  out <- p
  inds <- seq_along(p)[!is.na(p)]
    if (any((p[inds] < 0) | (p[inds] > 1)))
      stop("invalid proportions input")
  out[inds] <- log(p[inds]/(1-p[inds]))
  out[inds][p[inds] == 0] <- -Inf
  out[inds][p[inds] == 1] <- Inf
  out
  }
