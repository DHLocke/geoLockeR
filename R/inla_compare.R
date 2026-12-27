#' Compare models fit with INLA::inla in one ranked table
#'
#' @description
#' Puts the WAIC, DIC, and log marginal likelihood of several INLA models side by side, best model first. Lower WAIC and DIC are better; higher log marginal likelihood is better.
#'
#' INLA only calculates WAIC and DIC when asked, so fit models with `control.compute = list(dic = TRUE, waic = TRUE)` to compare on those.
#'
#' @param ... models fit with INLA::inla(), or a named list of them such as `see_inla() |> mget()`
#' @param rank_by the criterion used for ranking: "waic", "dic", or "mlik". By default, the first of these that is available for every model.
#'
#' @return a tibble with one row per model, best first. Columns are the model name (model), its rank (rank), the difference from the best model on the ranking criterion (delta, zero for the best model and larger for worse ones), WAIC and its effective number of parameters (waic, waic_p_eff), DIC and its effective number of parameters (dic, dic_p_eff), and the log marginal likelihood (mlik). Values that INLA did not calculate are NA.
#' @export
#'
#' @details
#' Models are only comparable when they are fit to the same observations, so there is a warning when the number of observations differs. The marginal likelihood is sensitive to the choice of priors.
#'
#' @seealso [see_inla()] for identifying INLA model objects in memory, [inla_table_fe()] for tables of fixed effects, and [inla_table_hyper()] for tables of hyperparameters
#' @examples
#' if (requireNamespace('INLA', quietly = TRUE)) {
#'   compute <- list(dic = TRUE, waic = TRUE)
#'   m1 <- INLA::inla(mpg ~ 1   , data = mtcars, control.compute = compute)
#'   m2 <- INLA::inla(mpg ~ disp, data = mtcars, control.compute = compute)
#'
#'   inla_compare(m1, m2)
#'   inla_compare(m1, m2, rank_by = 'dic')
#'
#'   # a named list works too
#'   inla_compare(list(intercept_only = m1, displacement = m2))
#' }
#'
#' # compare every INLA model in memory, copy/paste this into the console
#' # see_inla() |> mget() |> inla_compare()
inla_compare <- function(..., rank_by = NULL) {
  models <- rlang::dots_list(..., .named = TRUE)

  # a single list of models, rather than the models themselves
  if (length(models) == 1 && is.list(models[[1]]) && !inherits(models[[1]], 'inla')) {
    models <- models[[1]]
  }

  if (length(models) == 0) {
    cli::cli_abort("Supply at least one model fit with {.fn INLA::inla}.")
  }
  if (!all(purrr::map_lgl(models, inherits, what = 'inla'))) {
    cli::cli_abort("Every model must be fit with {.fn INLA::inla}.")
  }

  # unnamed list elements are named by their position
  model_names <- rlang::names2(models)
  unnamed <- model_names == ''
  model_names[unnamed] <- paste0('model_', seq_along(models))[unnamed]
  models <- unname(models) # so names do not carry over into the columns

  comparison <-
    tibble::tibble(
        model      = model_names
      , waic       = purrr::map_dbl(models, \(x) first_number(x$waic$waic))
      , waic_p_eff = purrr::map_dbl(models, \(x) first_number(x$waic$p.eff))
      , dic        = purrr::map_dbl(models, \(x) first_number(x$dic$dic))
      , dic_p_eff  = purrr::map_dbl(models, \(x) first_number(x$dic$p.eff))
      , mlik       = purrr::map_dbl(models, \(x) first_number(x$mlik))
    )

  criteria <- c('waic', 'dic', 'mlik')
  if (is.null(rank_by)) {
    available <- purrr::map_lgl(criteria, \(x) !anyNA(comparison[[x]]))
    if (!any(available)) {
      cli::cli_abort(c(
          "No criterion is available for every model."
        , "i" = "Refit with {.code control.compute = list(dic = TRUE, waic = TRUE)}."
      ))
    }
    rank_by <- criteria[available][1]
    if (rank_by != 'waic') {
      cli::cli_inform(c(
          "Ranking by {.val {rank_by}}, because WAIC is not available for every model."
        , "i" = "Refit with {.code control.compute = list(dic = TRUE, waic = TRUE)} to add it."
      ))
    }
  } else {
    rank_by <- rlang::arg_match0(rank_by, criteria)
    if (anyNA(comparison[[rank_by]])) {
      cli::cli_abort(c(
          "{.val {rank_by}} is not available for: {comparison$model[is.na(comparison[[rank_by]])]}."
        , "i" = "Refit with {.code control.compute = list(dic = TRUE, waic = TRUE)}."
      ))
    }
  }

  n_obs <- purrr::map_dbl(models, inla_n_obs)
  if (length(unique(n_obs[!is.na(n_obs)])) > 1) {
    cli::cli_warn("The models have different numbers of observations, so they are not comparable.")
  }

  # lower is better for WAIC and DIC, higher is better for the marginal likelihood
  score <- comparison[[rank_by]] * if (rank_by == 'mlik') -1 else 1

  comparison |>
    dplyr::mutate(
        rank = rank(score, ties.method = 'min')
      , delta = score - min(score)
      , .after = 'model'
    ) |>
    dplyr::arrange(rank)
}

# first value as a plain number, or NA when INLA did not calculate it
first_number <- function(x) {
  if (length(x) == 0) NA_real_ else as.numeric(x[[1]])
}

# number of observations that contributed to the fit, NA when INLA did not record it
inla_n_obs <- function(model) {
  local <- model$waic$local.waic
  if (is.null(local)) local <- model$dic$local.dic
  if (is.null(local)) NA_real_ else sum(!is.na(local))
}
