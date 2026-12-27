#' Plot fixed effects from model fit with INLA::inla
#'
#' @param inla_model a model fit with INLA::inla()
#' @param exponentiate exponentiate the estimates? Use TRUE for odds ratios from models with a logit link, or rate ratios from models with a log link. The reference line moves from 0 to 1, and the axis uses a log scale.
#'
#' @return a ggplot graph of fixed effects derived from a model fit with INLA::inla(). Dots are medians, error bars are 95% Credible Interval, the Bayesian analog to 95% Confidence Intervals.
#' @export
#'
#' @seealso [see_inla()] for identifying INLA model objects in memory and [inla_table_fe()] for extracting tables of fixed effects from INLA objects
#' @examplesIf requireNamespace('INLA', quietly = TRUE)
#' mtcars <- mtcars |> as.data.frame()         # get data
#' m1 <- INLA::inla(mpg ~ 1   , data = mtcars) # fit an intercept-only model
#' m2 <- INLA::inla(mpg ~ disp, data = mtcars) # fit another model
#' inla_plot_fe(m1)                            # fixed effects, m1
#' inla_plot_fe(m2)                            # fixed effects, m2
#'
#' # odds ratios from a logistic regression
#' m3 <- INLA::inla(am ~ mpg, data = mtcars, family = 'binomial', Ntrials = 1)
#' inla_plot_fe(m3, exponentiate = TRUE)
#'
#' # great when used in conjunction with [see_inla()]
#' # extract fixed effects from INLA models in memory
#' geoLockeR::see_inla() |> mget() |> purrr::map(inla_plot_fe)
#'
#' # bind together for custom graphing or export
#' see_inla() |> mget() |> purrr::map_dfr(inla_table_fe, .id = 'model')
#' see_inla() |> mget() |> purrr::map_dfr(inla_table_fe, .id = 'model') |>
#'   ggplot2::ggplot(ggplot2::aes(median, Predictors, color = model)) +
#'   ggplot2::geom_point(position = ggplot2::position_dodge(width = .5)) +
#'   ggplot2::geom_errorbar(ggplot2::aes(xmin = lower, xmax = upper), width = .5
#'   , orientation = 'y', position = ggplot2::position_dodge(width = .5)) +
#'   NULL
#'
#' # graph multiple models' fixed effects
#' see_inla() |> mget() |> purrr::map(inla_plot_fe)
inla_plot_fe <- function(inla_model, exponentiate = FALSE){
  fixed_effects <-
    inla_model |>
    purrr::pluck('summary.fixed') |>
    tibble::rownames_to_column(var = 'predictor')

  if (exponentiate) {
    fixed_effects <-
      fixed_effects |>
      dplyr::mutate(dplyr::across(c('0.025quant', '0.5quant', '0.975quant'), exp))
  }

  fixed_effects |>
    ggplot2::ggplot(ggplot2::aes(.data$`0.5quant`, .data$predictor)) +
    ggplot2::geom_vline(xintercept = if (exponentiate) 1 else 0) +
    ggplot2::geom_point() +
    ggplot2::geom_errorbar(ggplot2::aes(xmin = .data$`0.025quant`, xmax = .data$`0.975quant`), width = .5, orientation = 'y') +
    ggplot2::theme_bw() +
    (if (exponentiate) ggplot2::scale_x_log10()) +
    ggplot2::labs(
        x = if (exponentiate) 'Exponentiated median and 95% credible interval (log scale)' else 'Median and 95% credible interval'
      , y = 'Predictor'
    ) +
    NULL
}

