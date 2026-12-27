#' Table of hyperparameters from model fit with INLA::inla
#'
#' @description
#' Like [inla_table_fe()], but for hyperparameters. INLA reports variability as precision (1 / variance), which is hard to interpret, so precisions are converted to standard deviations by default.
#'
#' @param inla_model a model fit with INLA::inla()
#' @param to_sd convert precisions to standard deviations? Rows named "Precision for ..." become "SD for ...". Other hyperparameters are never changed.
#' @param digits number of decimal places to round to
#'
#' @return a tibble of hyperparameters derived from a model fit with INLA::inla(). Columns include the hyperparameter (Hyperparameters), median posterior estimate (median), and 95% Credible Interval, the Bayesian analog to 95% Confidence Intervals denoted with "lower" and "upper". There are no rows when the model has no hyperparameters.
#' @export
#'
#' @details
#' A standard deviation is 1 / sqrt(precision). Large precisions are small standard deviations, so the lower limit of one comes from the upper limit of the other. Medians and quantiles convert exactly this way; means do not, which is one reason the median is reported. For structured effects, such as "rw1" or unscaled "besag" models, this is a conditional standard deviation and not the overall spread of the effect.
#'
#' @seealso [inla_table_fe()] for tables of fixed effects, [inla_compare()] for comparing models, and [see_inla()] for identifying INLA model objects in memory
#' @examples
#' if (requireNamespace('INLA', quietly = TRUE)) {
#'   # a random intercept for the number of cylinders
#'   m1 <- INLA::inla(mpg ~ disp + f(cyl, model = 'iid'), data = mtcars)
#'
#'   inla_table_hyper(m1)                # standard deviations
#'   inla_table_hyper(m1, to_sd = FALSE) # precisions, as INLA reports them
#' }
inla_table_hyper <- function(inla_model, to_sd = TRUE, digits = 3) {
  hyper <- purrr::pluck(inla_model, 'summary.hyperpar')

  if (is.null(hyper) || nrow(hyper) == 0) {
    return(tibble::tibble(
        Hyperparameters = character()
      , median = numeric()
      , lower = numeric()
      , upper = numeric()
    ))
  }

  hyper_table <-
    tibble::tibble(
        Hyperparameters = rownames(hyper)
      , median = hyper[['0.5quant']]
      , lower  = hyper[['0.025quant']]
      , upper  = hyper[['0.975quant']]
    )

  if (to_sd) {
    # "Precision for ..." only: others, like the "precision parameter" of beta and
    # gamma models, are not 1 / variance
    is_precision <- grepl('^Precision for ', hyper_table$Hyperparameters)
    precision <- hyper_table[is_precision, ]
    hyper_table$median[is_precision] <- 1 / sqrt(precision$median)
    hyper_table$lower[is_precision]  <- 1 / sqrt(precision$upper) # limits swap
    hyper_table$upper[is_precision]  <- 1 / sqrt(precision$lower)
    hyper_table$Hyperparameters <- sub('^Precision for ', 'SD for ', hyper_table$Hyperparameters)
  }

  hyper_table |>
    dplyr::mutate(dplyr::across(c('median', 'lower', 'upper'), \(x) round(x, digits)))
}
