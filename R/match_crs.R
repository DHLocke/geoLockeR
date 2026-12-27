#' Put several layers in the same coordinate reference system (CRS)
#'
#' @description
#' This is `st_transform(layer, st_crs(to))` for many layers at once. It also reports what changed, and stops when a layer has no CRS.
#'
#' To match everything in memory to one layer, pipe in [see_sf()] or [see_spatial()]: `see_sf() |> match_crs(to = us_states)`.
#'
#' @param ... one or more sf layers, a list that contains sf layers, or a character vector of their names, like the one [see_sf()] and [see_spatial()] return. These can be combined.
#' @param to the CRS to match: a layer that already has it, or anything [sf::st_crs()] accepts, such as the EPSG code 5070. A raster from raster, terra, or stars works here too.
#'
#' @return a named list of the layers, in the order supplied, all in the CRS of to. The original objects are not changed. When layers are supplied by name, the to layer is left out.
#' @export
#'
#' @details
#' With the us_states, alaska, and hawaii layers from `library(spData)`, these two lines give the same result for one layer:
#'
#' ```r
#' sf::st_transform(alaska, sf::st_crs(us_states))
#' match_crs(alaska, to = us_states)$alaska
#' ```
#'
#' For several layers, match_crs() replaces repeating that line for each one:
#'
#' ```r
#' alaska_matched <- sf::st_transform(alaska, sf::st_crs(us_states))
#' hawaii_matched <- sf::st_transform(hawaii, sf::st_crs(us_states))
#'
#' layers <- match_crs(alaska, hawaii, to = us_states)
#' ```
#'
#' When layers are supplied by name, as they are when piping from see_sf() or see_spatial():
#'
#' * the to layer is left out, because it is the one being matched
#' * only layers in memory are found. Datasets from a package, like alaska after `library(spData)`, are not in memory until they are loaded with `data(alaska)`.
#'
#' Anything in a list, or found by see_spatial(), that is not an sf layer is skipped and reported.
#'
#' Layers that already match are returned as they are. A layer without a CRS cannot be transformed, so there is an error naming it. If you know what its CRS is, set it first with [sf::st_set_crs()].
#'
#' Rasters can be matched to, but not transformed, because reprojecting a raster changes its cell values. Use terra::project() or stars::st_warp() for that.
#'
#' @seealso [see_sf()] and [see_spatial()] to find the layers in memory, [see_crs()] to see the CRS of every layer in memory, and [sf::st_transform()], which does the work
#' @examples
#' library(spData) # us_states, alaska, and hawaii each have a different CRS
#'
#' layers <- match_crs(us_states, alaska, hawaii, to = 5070)
#' names(layers)
#' layers$alaska
#'
#' # match to another layer instead of a code
#' layers <- match_crs(alaska, hawaii, to = us_states)
#'
#' # the same as st_transform() with st_crs()
#' identical(
#'     layers$alaska
#'   , sf::st_transform(alaska, sf::st_crs(us_states))
#' )
#'
#' # a list of layers works too
#' layers <- match_crs(layers, to = 5070)
#'
#' # match every other sf layer in memory to us_states
#' # local() keeps your own layers out of this example, leave it off in your work
#' local({
#'   data(us_states, alaska, hawaii, package = 'spData', envir = environment())
#'   layers <- see_sf() |> match_crs(to = us_states)
#'   names(layers) # alaska and hawaii, without us_states
#' })
#'
#' # in your work, load your layers first, such as with data(alaska) or sf::st_read()
#' # see_sf() |> match_crs(to = us_states)
#'
#' # to replace your originals with the matched layers, add list2env()
#' # see_sf() |> match_crs(to = us_states) |> list2env(globalenv())
match_crs <- function(..., to) {
  if (missing(to)) {
    cli::cli_abort("Supply {.arg to}, the layer or CRS to match, such as {.code to = tracts} or {.code to = 5070}.")
  }

  # the name of the to layer, when it is one, such as "tracts" in to = tracts
  to_name <- rlang::enexpr(to)
  to_name <- if (is.symbol(to_name)) as.character(to_name) else character()

  supplied <- rlang::dots_list(..., .named = TRUE)
  if (length(supplied) == 0) {
    cli::cli_abort("Supply at least one layer.")
  }

  env <- rlang::caller_env()
  is_sf <- \(x) inherits(x, c('sf', 'sfc'))

  # each thing supplied is a layer, a list of layers, or names from see_sf() or see_spatial()
  is_names <- purrr::map_lgl(supplied, \(x) is.character(x) || is.null(x))
  is_list  <- purrr::map_lgl(supplied, \(x) is.list(x) && !is.object(x))

  # one that is something else was probably a mistake
  not_sf <- names(supplied)[!is_names & !is_list & !purrr::map_lgl(supplied, is_sf)]
  if (length(not_sf) > 0) {
    cli::cli_abort(c(
        "Only sf layers can be transformed, and {.val {not_sf}} {?is/are} not."
      , "i" = "For rasters, use {.fn terra::project} or {.fn stars::st_warp}."
    ))
  }

  # names become a list of the layers they refer to, without the to layer
  supplied[is_names] <- purrr::map(supplied[is_names], \(x) {
    layer_names <- setdiff(as.character(x), to_name)
    not_found <- layer_names[!rlang::env_has(env, layer_names, inherit = TRUE)]
    if (length(not_found) > 0) {
      cli::cli_abort("Cannot find {.val {not_found}}.", call = env)
    }
    rlang::env_get_list(env, layer_names, inherit = TRUE)
  })

  # put everything in one flat list
  layers <- purrr::map2(supplied, names(supplied), \(x, name) if (is_sf(x)) rlang::set_names(list(x), name) else x)
  layers <- do.call(c, unname(layers))

  unnamed <- rlang::names2(layers) == ''
  names(layers)[unnamed] <- paste0('layer_', seq_along(layers))[unnamed]

  # other things in a list or in memory are skipped
  keep <- purrr::map_lgl(layers, is_sf)
  skipped <- names(layers)[!keep]
  layers <- layers[keep]

  if (length(layers) == 0) {
    cli::cli_abort(c(
        "There are no sf layers to match{if (length(to_name) > 0) paste0(', other than ', to_name)}."
      , "i" = if (any(is_names)) "Datasets from a package are not in memory until you load them, such as with {.code data(alaska)}."
    ))
  }

  target <- sf::st_crs(to)
  if (is.na(target)) {
    cli::cli_abort("{.arg to} has no CRS to match.")
  }

  no_crs <- purrr::map_lgl(layers, \(x) is.na(sf::st_crs(x)))
  if (any(no_crs)) {
    cli::cli_abort(c(
        "{.val {names(layers)[no_crs]}} {?has/have} no CRS, so cannot be transformed."
      , "i" = "If you know the CRS, set it first with {.fn sf::st_set_crs}."
    ))
  }

  matched <- purrr::map_lgl(layers, \(x) sf::st_crs(x) == target)
  from <- purrr::map_chr(layers, \(x) crs_label(sf::st_crs(x)))
  changes <- ifelse(matched, 'already matched', paste('transformed from', from))

  report <- c(
      paste('Matching to', crs_label(target))
    , stats::setNames(paste0(names(layers), ': ', changes), rep('*', length(layers)))
    , stats::setNames(paste0(skipped, rep(': skipped, not an sf layer', length(skipped))), rep('!', length(skipped)))
  )
  # doubled braces, so cli prints the names as they are
  cli::cli_inform(gsub('([{}])', '\\1\\1', report))

  layers[!matched] <- purrr::map(layers[!matched], sf::st_transform, crs = target)
  layers
}

# a short description of a CRS, such as "WGS 84 (EPSG:4326)"
crs_label <- function(crs) {
  name <- crs$Name
  if (is.null(name) || name %in% c(NA, '', 'unnamed', 'unknown')) name <- 'an unnamed CRS'
  if (is.na(crs$epsg)) name else paste0(name, ' (EPSG:', crs$epsg, ')')
}
