#' Pick the best of several models, summarize it, and plot its predictions
#'
#' @description
#' Compares two or more models with [performance::compare_performance()], prints the summary of the best one, and plots its predictions with [ggeffects::ggpredict()].
#'
#' @param ... two or more models, or a list of them
#' @param terms the predictors to plot, as a character vector passed to [ggeffects::ggpredict()]. The first is the x-axis, the second sets the colors, and the third makes panels. If not supplied, the first two predictors in the best model are used, see Default terms below.
#'
#' @return a ggplot graph of the best model's predictions. The name of the best model is reported as a message, and its summary is printed.
#' @export
#'
#' @details
#' The best model has the highest overall score across all the fit measures that compare_performance() calculates, which is not always the model with the lowest AIC.
#'
#' Terms must be in the best model, so when the models have different predictors, choose terms they share. Terms can include the levels or values to plot, such as "wt \[2, 3, 4\]", which ggpredict() explains.
#'
#' @section Default terms:
#' When terms is not supplied, the plot shows the first two predictors in the best model, in the order they appear in its formula. The first is the x-axis and the second sets the colors. For example, if `mpg ~ wt + cyl + hp` is the best model, wt is the x-axis and there is a color for each cyl.
#'
#' Predictors that are not plotted, like hp, are held constant by ggpredict(): numeric variables at their mean, and factors at their reference level.
#'
#' If the best model has only one predictor, that one is plotted. If it has none, like `mpg ~ 1`, there is an error because there is nothing to plot.
#'
#' @seealso [inla_compare()] for comparing models fit with INLA
#' @examples
#' if (requireNamespace('performance', quietly = TRUE) &&
#'     requireNamespace('ggeffects', quietly = TRUE)) {
#'   cars <- mtcars |> dplyr::mutate(cyl = factor(cyl))
#'   m1 <- lm(mpg ~ wt            , data = cars)
#'   m2 <- lm(mpg ~ wt + cyl      , data = cars)
#'   m3 <- lm(mpg ~ wt + cyl + hp , data = cars)
#'
#'   # terms not supplied, so the first two predictors in the best model: wt and cyl
#'   select_and_plot_mod(m1, m2, m3)
#'
#'   # choose what to plot
#'   select_and_plot_mod(m2, m3, terms = c('cyl', 'wt'))
#' }
select_and_plot_mod <- function(..., terms = NULL) {
  rlang::check_installed(c('performance', 'ggeffects', 'insight'))

  mods <- rlang::dots_list(..., .named = TRUE)

  # a single list of models, rather than the models themselves
  if (length(mods) == 1 && is.list(mods[[1]]) && !is.object(mods[[1]])) {
    mods <- mods[[1]]
  }
  if (length(mods) < 2) {
    cli::cli_abort("Supply at least two models to compare.")
  }

  # compare by position, since models can be unnamed or share a name
  mod_names <- rlang::names2(mods)
  unnamed <- mod_names == ''
  mod_names[unnamed] <- paste0('model_', seq_along(mods))[unnamed]
  names(mods) <- paste0('mod_', seq_along(mods))

  winner <-
    mods |>
    performance::compare_performance(rank = TRUE) |>
    tibble::as_tibble() |>
    dplyr::arrange(dplyr::desc(.data$Performance_Score)) |>
    dplyr::slice(1) |>
    dplyr::pull('Name') |>
    match(names(mods))

  winning_mod <- mods[[winner]]
  cli::cli_inform("Best of {length(mods)} models: {.strong {mod_names[winner]}}")

  predictors <- insight::find_predictors(winning_mod, flatten = TRUE)

  if (is.null(terms)) {
    if (length(predictors) == 0) {
      cli::cli_abort("The best model, {mod_names[winner]}, has no predictors to plot.")
    }
    terms <- predictors[seq_len(min(2, length(predictors)))]
  }

  # "wt [2, 3]" is the predictor wt
  not_in_model <- setdiff(trimws(sub('\\[.*$', '', terms)), predictors)
  if (length(not_in_model) > 0) {
    cli::cli_abort(c(
        "{.val {not_in_model}} {?is/are} not in the best model, {mod_names[winner]}."
      , "i" = "Its predictors are {.val {predictors}}."
    ))
  }

  graph <-
    winning_mod |>
    ggeffects::ggpredict(terms = terms) |>
    plot()

  print(summary(winning_mod))
  graph
}
