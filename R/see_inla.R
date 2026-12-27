#' get names of INLA models in memory as character vector
#'
#' @description
#' Lists the models fit with INLA::inla(). Other objects made with INLA, such as meshes, are left out.
#'
#' @param env the environment to search, by default the one see_inla() is called from
#' @return a character vector of the names of INLA models
#' @export
#' @seealso [inla_plot_fe()] for plotting fixed effects and, [inla_table_fe()] for extracting tables of fixed effects from INLA objects
#'
#' @examplesIf requireNamespace('INLA', quietly = TRUE)
#' # These examples only work when copy/pasted into the console since they refer to your environment
#' see_inla()                                   # nothing if you have no INLA objects
#' mtcars <- mtcars |> as.data.frame()          # get data
#' m1 <- INLA::inla(mpg ~ 1   , data = mtcars)  # fit an intercept-only model
#' m2 <- INLA::inla(mpg ~ disp, data = mtcars)  # fit another model
#' see_inla()                                   # character vector of models
#' see_inla() |> mget()                         # list of actual models, ripe for map(...)
see_inla <- function(env = rlang::caller_env()) {
  all_items <- rlang::env_get_list(env, ls(envir = env))
  are_inla <- vapply(all_items, inherits, logical(1), what = 'inla') # fitted models only, not meshes and other helpers
  as.character(names(all_items)[are_inla])
}
