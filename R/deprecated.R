#' Deprecated functions in LockeR
#'
#' @description
#' These functions were renamed. The old names still work, but give a warning
#' that points to the new name. Please use the new names in new code.
#'
#' | Old name | New name |
#' |---|---|
#' | `get_inla()` | [see_inla()] |
#' | `get_crs()` | [see_crs()] |
#' | `to_cel()` | [fahr_to_cel()] |
#' | `to_fahr()` | [cel_to_fahr()] |
#'
#' @param env,sf_or_all see [see_inla()] and [see_crs()]
#' @param fahr degrees Fahrenheit, see [fahr_to_cel()]
#' @param celsius degrees Celsius, see [cel_to_fahr()]
#'
#' @return the same as the function that replaces it
#' @name LockeR-deprecated
#' @keywords internal
NULL

#' @rdname LockeR-deprecated
#' @export
get_inla <- function(env = rlang::caller_env()) {
  force(env) # look where get_inla() was called from, not inside get_inla()
  .Deprecated("see_inla", package = "LockeR")
  see_inla(env)
}

#' @rdname LockeR-deprecated
#' @export
get_crs <- function(env = rlang::caller_env(), sf_or_all = c("all", "sf")) {
  force(env) # look where get_crs() was called from, not inside get_crs()
  .Deprecated("see_crs", package = "LockeR")
  see_crs(env, sf_or_all)
}

#' @rdname LockeR-deprecated
#' @export
to_cel <- function(fahr) {
  .Deprecated("fahr_to_cel", package = "LockeR")
  fahr_to_cel(fahr)
}

#' @rdname LockeR-deprecated
#' @export
to_fahr <- function(celsius) {
  .Deprecated("cel_to_fahr", package = "LockeR")
  cel_to_fahr(celsius)
}
