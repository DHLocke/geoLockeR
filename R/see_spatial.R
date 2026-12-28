#' get spatial (sf, sp, raster, terra, stars) objects in memory as character vector
#'
#' @description
#' Like see_sf() but includes sp (points, lines, polygons, pixels, and grids), raster (layers, stacks, and bricks), terra (SpatRaster and SpatVector), and stars types, too.
#'
#' @import sf
#' @param env the environment to search, by default the one see_spatial() is called from
#' @return a character vector
#' @export
#'
#' @seealso [see_sf()] is like see_spatial but only returns sf objects, [see_crs()] reports the coordinate reference system, it follows see_sf and see_spatial nicely
#'
#' @examples
#' # These examples only work when copy/pasted into the console since they refer to your environment
#' see_spatial()            # nothing
#' library(spData)          # load a few datasets from the spData package
#' data(alaska)             # sf data
#' data(house)              # sp data
#' elev_file <- system.file("raster/elev.tif", package = "spData")
#' if (requireNamespace("raster", quietly = TRUE)) {
#'   elev <- raster::raster(elev_file)       # RasterLayer data
#'   elev_stack <- raster::stack(elev, elev) # RasterStack data
#' }
#' if (requireNamespace("terra", quietly = TRUE)) {
#'   elev_terra <- terra::rast(elev_file)    # SpatRaster data, from terra
#' }
#' if (requireNamespace("stars", quietly = TRUE)) {
#'   elev_stars <- stars::read_stars(elev_file) # stars data
#' }
#' see_spatial()            # returns alaska, elev, elev_stack, elev_stars, elev_terra, house
#' see_sf()                 # character string of sf objects, only alaska here
see_spatial <- function(env = rlang::caller_env()) {
  all_items <- rlang::env_get_list(env, ls(envir = env))
  are_sf <- unlist(lapply(all_items, rlang::inherits_any, c('sf'
    , 'SpatialPoints', 'SpatialLines', 'SpatialPolygons', 'SpatialGrid' # sp
    , 'RasterLayer', 'RasterStack', 'RasterBrick' # raster
    , 'SpatRaster', 'SpatVector' # terra
    , 'stars', 'stars_proxy')))  # stars
  names(all_items)[are_sf]
}
