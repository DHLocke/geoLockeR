#' run any simple features function in parallel
#'
#' @description
#' Splits an sf object into pieces, runs an sf function on each piece on its own core, and puts the results back together in the original order. This speeds up larger processing tasks, such as overlays with st_intersection().
#'
#' @details
#' The result can be an sf object or data frame, a geometry column (sfc), a matrix (such as from st_distance()), or a list (such as from st_intersects()). For geometry columns, sf_func is run once more on the combined pieces, so that functions like st_union() return a single geometry.
#'
#' Each piece is processed separately, so avoid functions that compare the rows of sf_df with each other. Starting the extra cores takes time, so small jobs can be slower than without st_parallel().
#'
#' This uses forking, which Windows does not support. On Windows use `n_cores = 1`.
#'
#' Thanks Phil Donovan @philip_donovan, originally posted here https://www.spatialanalytics.co.nz/post/2018/04/01/fixing-st-par/
#'
#' @import parallel
#' @param sf_df simple features data frame. This is the input sf object.
#' @param sf_func the sf function you wish to perform
#' @param n_cores the number of cores to use, see parallel::detectCores() for how many you have
#' @param ... other arguments passed on to sf_func
#'
#' @return the combined result of applying sf_func to each piece of sf_df
#' @export
#'
#' @examples
#' library(sf)
#' library(spData)
#' data(us_states)
#' us_states |> plot()
#'
#' # make points within states
#' # make a bounding box
#' us_states_union <-
#'   us_states |>
#'   dplyr::group_by() |>
#'   dplyr::summarise()
#'
#' # make points inside polygon
#' sample_size <- 1e4
#' us_points <-
#'   sf::st_sample(us_states_union, size = sample_size) |>
#'   sf::st_as_sf() |>
#'   tibble::rowid_to_column(var = 'id')
#'
#' # spatially join the points to the original polygons with sf::st_intersection
#' # withOUT parallelization
#' start.time <- Sys.time()
#' intersect_serial <-
#'   us_points |>
#'    st_intersection(us_states)
#' end.time <- Sys.time()
#' end.time - start.time # elapsed time, in serial
#'
#' # now WITH parallelization, but first how many cores are available?
#' parallel::detectCores()  # n_cores needs to be less than this number
#' n_cores <- if (.Platform$OS.type == 'windows') 1 else 2 # Windows can only use 1
#' start.time <- Sys.time()
#' intersect_parallel <-
#'   us_points |>
#'   st_parallel(
#'       sf_func = st_intersection
#'     , n_cores = n_cores
#'     , us_states
#'   )
#' end.time <- Sys.time()
#' end.time - start.time # elapsed time, in parallel, usually faster (about as fast as there are cores)
#'
#' # distances come back as a matrix, one row per point
#' us_points[1:10, ] |>
#'   st_parallel(st_distance, n_cores = n_cores, us_states[1:3, ])
st_parallel <- function(sf_df, sf_func, n_cores, ...){

  # Create a vector to split the data set up by, in contiguous pieces so that row order is kept.
  n_pieces <- max(1, min(n_cores, nrow(sf_df)))
  split_vector <- sort(rep_len(seq_len(n_pieces), nrow(sf_df)))

  # Perform GIS analysis
  split_results <- split(sf_df, split_vector) |>
    unname() |>
    parallel::mclapply(function(x) sf_func(x, ...), mc.cores = n_cores)

  # mclapply returns errors instead of stopping
  failed <- vapply(split_results, inherits, logical(1), what = "try-error")
  if (any(failed)) {
    stop("sf_func failed: ", conditionMessage(attr(split_results[[which(failed)[1]]], "condition")))
  }

  # Combine results back together. Method of combining depends on the output from the function.
  first <- split_results[[1]]
  if (is.matrix(first)) {
    result <- do.call("rbind", split_results)
    if (inherits(first, "units")) { # rbind drops the units that st_distance returns
      attr(result, "units") <- attr(first, "units")
      class(result) <- class(first)
    }
  } else if (inherits(first, "sfc")) {
    result <- do.call("c", split_results)
    result <- sf_func(result) # do.call combines the list but there are still n_cores of the geometry which had been split up. Running st_union or st_collect gathers them up into one, as is the expected output of these two functions.
  } else if (inherits(first, "data.frame")) { # sf objects are data frames, too
    result <- do.call("rbind", split_results)
  } else if (is.list(first)) { # includes sgbp
    result <- do.call("c", split_results)
    names(result) <- NULL
  } else {
    stop("Unknown class. st_parallel only accepts the following outputs at present: sfc, list, sf, matrix, sgbp.")
  }

  # Return result
  return(result)
}
