#' set up directories
#'
#' @description
#' This creates commonly-used directories quickly, instead of manually making each folder, one at a time. It first checks which folders already exist and tells you about them. Those are left alone, along with everything in them, and only the missing folders are made.
#'
#' @param proj_root the project's root folder, this is where the new folders will be created. It must already exist.
#' @param folders a vector of strings containing the names of the folders to make. By default figures, scripts, input_data, output_tables, zipped_inputs, and saved_sessions.
#'
#' @return nothing, called to create folders. Messages report which folders already existed and which were created.
#' @export
#'
#' @seealso [save_fig()] for saving graphs to the figures folder
#'
#' @examples
#' # a temporary folder for this example, use your project's folder instead
#' proj_root <- file.path(tempdir(), 'my_project')
#' dir.create(proj_root)
#'
#' # make the default folders
#' set_up_dirs(proj_root)
#' list.files(proj_root)
#'
#' # safe to run again, existing folders are reported and left alone
#' set_up_dirs(proj_root)
#'
#' # or choose your own, here figures already exists and maps is new
#' set_up_dirs(proj_root, folders = c('figures', 'maps'))
set_up_dirs <-
  function(proj_root
           , folders = c(
               'figures'
             , 'scripts'
             , 'input_data'
             , 'output_tables'
             , 'zipped_inputs'
             , 'saved_sessions'
           )) {
    if (!dir.exists(proj_root)) {
      cli::cli_abort("The project folder {.path {proj_root}} does not exist.")
    }

    # which folders are already there?
    already_there <- dir.exists(file.path(proj_root, folders))
    existing <- folders[already_there]
    missing_folders <- folders[!already_there]

    if (length(existing) > 0) {
      cli::cli_inform(c("i" = "Already {cli::qty(existing)}exist{?s/}, left alone: {.path {existing}}"))
    }

    # make only the ones that are not
    created <- vapply(file.path(proj_root, missing_folders), dir.create, logical(1))
    if (any(created)) {
      cli::cli_inform(c("v" = "Created: {.path {missing_folders[created]}}"))
    }

    invisible(NULL)
  }
