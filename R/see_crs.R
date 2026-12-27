#' get the coordinate reference system (CRS) for spatial objects in memory
#'
#' @param env the environment to search, by default the one see_crs() is called from
#' @param sf_or_all "all" (default) reports every type found by [see_spatial()], "sf" reports sf objects only
#'
#' @return a tibble with one row per object: its name (sf_dataset), epsg code, the CRS as input, and Wkt
#' @export
#' @import spData
#'
#' @seealso [see_sf()], [see_spatial()]
#'
#' @examples
#' library(sf)
#' library(spData) # package of spatial data, see also 'spDataLarge'
#' data(alaska)
#' data(nz)
#' data(urban_agglomerations)
#' see_crs()
#' see_crs(sf_or_all = "sf")
see_crs <- function(env = rlang::caller_env(), sf_or_all = c("all", "sf")) {
  sf_or_all <- match.arg(sf_or_all)
  vars <- if (sf_or_all == "sf") see_sf(env) else see_spatial(env)
  crs <- lapply(rlang::env_get_list(env, as.character(vars)), sf::st_crs)

  tibble::tibble(
    sf_dataset = as.character(vars),
    epsg  = unname(vapply(crs, function(x) as.integer(x$epsg), integer(1))),
    input = unname(vapply(crs, function(x) as.character(x$input), character(1))),
    Wkt   = unname(vapply(crs, function(x) as.character(x$wkt), character(1)))
  )
}
