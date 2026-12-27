# # see which objects are of type sf
# # thanks Kelly Hondula
# # https://scholar.google.com/citations?user=Xdhvu9QAAAAJ&hl=en
#' get sf objects in memory as character vector
#'
#' @import sf
#' @param env the environment to search, by default the one see_sf() is called from
#' @return a character vector
#' @export
#'
#' @seealso [see_spatial()] a more generalized version of see_sf, [see_crs()] reports the coordinate reference system, it follows see_sf and see_spatial nicely.
#'
#' @examples
#' # These examples only work when copy/pasted into the console since they refer to your environment
#' see_sf()                 # nothing
#' library(spData)          # load a few datasets from the spData package
#' data(alaska)
#' data(nz)
#' data(urban_agglomerations)
#' see_sf()                 # character string of sf objects, alaska, nz, urban_agglomerations
see_sf <- function(env = rlang::caller_env()) {
  all_items <- rlang::env_get_list(env, ls(envir = env))
  are_sf <- unlist(lapply(all_items, rlang::inherits_any, "sf"))
  names(all_items)[are_sf]
}
