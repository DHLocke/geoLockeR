#' Download Urban FIA and FIA tables
#'
#' @description
#' `ufia_get()` downloads the Urban Forest Inventory and Analysis (Urban FIA) tables and `fia_get()` downloads the standard Forest Inventory and Analysis (FIA) tables.
#'
#' `ufia_get()` gets every Urban FIA table, for every city and state, from one national zip file on the [Urban DataMart](https://research.fs.usda.gov/products/dataandtools/urban-datamart).
#'
#' `fia_get()` gets tables from the US Forest Service's [FIA DataMart](https://research.fs.usda.gov/products/dataandtools/fia-datamart) as zip files, unzips them into one folder of CSVs, and logs what happened. By default it gets them for the 27 states that also have Urban FIA plots. It is safe to run again: files that are already there are skipped, so an interrupted download picks up where it stopped.
#'
#' @param states two-letter state abbreviations. By default the 27 states with Urban FIA plots. DC is not available, see Details.
#' @param tables which tables to download: `'core'` (the default) for the 16 listed in Details, `'all'` for every table, or the names of the ones you want, such as `c('PLOT', 'TREE')`. `'core'` can be combined with other names.
#' @param dir the folder to save the CSVs into. It is made if it does not exist. By default, `'FIADB_URBAN_ENTIRE_CSV'` for `ufia_get()` and `'FIADB_CSV'` for `fia_get()`, both in the working directory. These are the folders [ufia_read()] and [fia_read()] look in.
#' @param reference if TRUE, the default, also downloads the national reference tables, such as REF_SPECIES and REF_FOREST_TYPE
#' @param keep_zips if TRUE, keeps the zip files in a folder called `_zips` inside `dir`. FALSE by default.
#' @param tries number of times to try each file before giving up, 3 by default
#' @param base_url web address of the folder holding the zip files. Only needed if the DataMart moves.
#' @param url web address of the zip file with every Urban FIA table as a CSV. Only needed if the DataMart moves.
#' @param overwrite if TRUE, `ufia_get()` downloads the tables again and replaces the ones in `dir`. Use this when FIA releases new data. FALSE by default, which does nothing when the tables are already there.
#'
#' @return a tibble with one row per zip file, returned invisibly. `ufia_get()` has one zip file, so one row. The columns are `name`, such as "RI_PLOT", and `status`, which is "ok", "skipped", or "failed: " followed by the reason. Files that fail also give a warning.
#' @order 2
#' @export
#'
#' @details
#' For `fia_get()`, the core tables are:
#' * plots and trees: PLOT, COND, SUBPLOT, SUBP_COND, TREE, SEEDLING, SITETREE
#' * population estimation: POP_EVAL, POP_EVAL_GRP, POP_EVAL_TYP, POP_ESTN_UNIT, POP_STRATUM, POP_PLOT_STRATUM_ASSGN
#' * sample organization and geography: SURVEY, COUNTY, PLOTGEOM
#'
#' The standard FIA files are large. Every table for all 27 states is many GB, and the tree tables for states such as TX, MN, WI and MO are the largest. Try one small state first, like Rhode Island (abbreviated "RI").
#'
#' DC has Urban FIA plots, but the DataMart has no standard FIA files for it.
#'
#' `fia_get()` saves its log in `dir` as `_download_log.csv` and updates it after each file. To download newer versions of files you already have, delete them or use a new folder.
#'
#' @section FIA user guides:
#' - [Urban Forest Inventory and Analysis Database user guide](https://research.fs.usda.gov/understory/urban-forest-inventory-and-analysis-database-user-guide), for the Urban FIA tables
#' - [Forest Inventory and Analysis Database user guide](https://research.fs.usda.gov/understory/forest-inventory-and-analysis-database-user-guide-nfi), for the standard FIA tables
#'
#' @seealso [ufia_read()] and [fia_read()] to read the tables
#'
#' @examples
#' \dontrun{
#' # every Urban FIA table
#' ufia_get()
#' ufia_read('ID_PLOT')
#'
#' # FIA, starting small: two tables for Rhode Island
#' fia_get('RI', tables = c('PLOT', 'COND'))
#' plots <- read.csv('FIADB_CSV/RI_PLOT.csv')
#'
#' # the core tables for Maryland and Pennsylvania
#' fia_get(c('MD', 'PA'))
#'
#' # the core tables for all 27 states with Urban FIA plots
#' log <- fia_get()
#'
#' # did anything fail? Run it again to retry only those
#' log[startsWith(log$status, 'failed'), ]
#' }
fia_get <- function(
    states = c(
        'CA', 'CT', 'DE', 'IL', 'IN', 'IA', 'KS', 'ME', 'MD'
      , 'MA', 'MI', 'MN', 'MO', 'NE', 'NJ', 'NY', 'ND', 'OH'
      , 'OR', 'PA', 'RI', 'TX', 'VT', 'VA', 'WA', 'WV', 'WI'
    )
  , tables = 'core'
  , dir = getOption('fia.dir', 'FIADB_CSV')
  , reference = TRUE
  , keep_zips = FALSE
  , tries = 3
  , base_url = 'https://apps.fs.usda.gov/fia/datamart/CSV'
) {
  states <- unique(toupper(states))
  tables <- unique(toupper(tables))

  not_states <- states[!grepl('^[A-Z]{2}$', states)]
  if (length(not_states) > 0) {
    cli::cli_abort("{.arg states} must be two-letter abbreviations, not {.val {not_states}}.")
  }
  if ('DC' %in% states) {
    cli::cli_abort("The FIA DataMart has no standard FIA files for DC. Remove it from {.arg states}.")
  }

  # ---- list the zip files, and a CSV that each one should contain ----
  if ('ALL' %in% tables) {
    # one zip per state, holding every table
    jobs <- data.frame(name = states, expect = paste0(states, '_PLOT.csv', recycle0 = TRUE))
  } else {
    if ('CORE' %in% tables) {
      tables <- union(
          c(
              'PLOT', 'COND', 'SUBPLOT', 'SUBP_COND', 'TREE', 'SEEDLING', 'SITETREE'
            , 'POP_EVAL', 'POP_EVAL_GRP', 'POP_EVAL_TYP', 'POP_ESTN_UNIT'
            , 'POP_STRATUM', 'POP_PLOT_STRATUM_ASSGN'
            , 'SURVEY', 'COUNTY', 'PLOTGEOM'
          )
        , setdiff(tables, 'CORE')
      )
    }
    each <- expand.grid(table = tables, state = states, stringsAsFactors = FALSE)
    name <- paste0(each$state, '_', each$table, recycle0 = TRUE)
    jobs <- data.frame(name = name, expect = paste0(name, '.csv', recycle0 = TRUE))
  }
  if (reference) {
    jobs <- rbind(data.frame(name = 'FIADB_REFERENCE', expect = 'REF_SPECIES.csv'), jobs)
  }

  # ---- set up ----
  make_dir(dir)

  # big files need more than R's usual 60 seconds
  old_options <- options(timeout = max(3600, getOption('timeout')))
  on.exit(options(old_options), add = TRUE)

  # unzip here first, so a half-finished file is never mistaken for a complete one
  work_dir <- tempfile('_in_progress_', tmpdir = dir)
  on.exit(unlink(work_dir, recursive = TRUE), add = TRUE)

  log_file <- file.path(dir, '_download_log.csv')
  log <-
    if (file.exists(log_file)) {
      utils::read.csv(log_file, colClasses = 'character')[c('name', 'status')]
    } else {
      data.frame(name = character(), status = character())
    }

  # ---- download ----
  jobs$status <- NA_character_
  for (i in seq_len(nrow(jobs))) {
    name <- jobs$name[i]
    started <- Sys.time()

    # A state's zip of every table is only done if the log says so, because its
    # PLOT table may be there from downloading the core tables
    done <- file.exists(file.path(dir, jobs$expect[i])) &&
      (!name %in% states || 'ok' %in% log$status[log$name == name])

    if (done) {
      status <- 'skipped'
    } else {
      status <- get_fia_zip(paste0(base_url, '/', name, '.zip'), jobs$expect[i], dir, work_dir, tries, keep_zips)

      # save the log every time, in case the next file is interrupted
      log <- rbind(log[log$name != name, ], data.frame(name = name, status = status))
      utils::write.csv(log, log_file, row.names = FALSE)
    }

    jobs$status[i] <- status
    seconds <- round(as.numeric(difftime(Sys.time(), started, units = 'secs')))
    cli::cli_inform("[{i}/{nrow(jobs)}] {name}: {status} ({seconds}s)")
  }

  # ---- report ----
  failed <- jobs$name[startsWith(jobs$status, 'failed')]
  cli::cli_inform(c(
      "v" = "{sum(jobs$status == 'ok')} downloaded, {sum(jobs$status == 'skipped')} already there, {length(failed)} failed."
    , "i" = "Log: {.path {log_file}}"
  ))
  if (length(failed) > 0) {
    cli::cli_warn(c(
        "{length(failed)} file{?s} could not be downloaded: {failed}."
      , "i" = "Run it again to retry only what is missing."
    ))
  }

  invisible(tibble::as_tibble(jobs[c('name', 'status')]))
}

#' @rdname fia_get
#' @order 1
#' @export
ufia_get <- function(
    dir = getOption('ufia.dir', 'FIADB_URBAN_ENTIRE_CSV')
  , overwrite = FALSE
  , keep_zips = FALSE
  , tries = 3
  , url = 'https://apps.fs.usda.gov/fia/datamart/urban/FIADB_URBAN_ENTIRE_CSV.zip'
) {
  name <- 'FIADB_URBAN_ENTIRE_CSV'
  # this is moved into place last, so if it is there, the rest are too
  expect <- 'ID_PLOT.csv'

  if (!overwrite && file.exists(file.path(dir, expect))) {
    cli::cli_inform(c(
        "v" = "The Urban FIA tables are already in {.path {dir}}."
      , "i" = "Use {.code overwrite = TRUE} to download them again."
    ))
    return(invisible(tibble::tibble(name = name, status = 'skipped')))
  }
  make_dir(dir)
  old_options <- options(timeout = max(3600, getOption('timeout')))
  on.exit(options(old_options), add = TRUE)
  work_dir <- tempfile('_in_progress_', tmpdir = dir)
  on.exit(unlink(work_dir, recursive = TRUE), add = TRUE)

  cli::cli_inform("Downloading {name}.zip. This can take a few minutes.")
  status <- get_fia_zip(url, expect, dir, work_dir, tries, keep_zips)

  if (status == 'ok') {
    ufia_clear_cache() # so ufia_read() does not return the old tables
    cli::cli_inform(c("v" = "The Urban FIA tables are in {.path {dir}}."))
  } else {
    # doubled braces, so cli prints the message as it is
    reason <- gsub('([{}])', '\\1\\1', status)
    cli::cli_warn(c("{name}.zip could not be downloaded.", "x" = reason))
  }
  invisible(tibble::tibble(name = name, status = status))
}

make_dir <- function(dir, call = rlang::caller_env()) {
  dir.create(dir, recursive = TRUE, showWarnings = FALSE)
  if (!dir.exists(dir)) {
    cli::cli_abort("The folder {.path {dir}} could not be made.", call = call)
  }
}

# Download one zip file and move its CSVs into dir. expect is a CSV it should
# contain, which is moved last. Returns "ok", or "failed: " and the reason.
# Everything happens in work_dir first, so a half-finished file is never
# mistaken for a complete one.
get_fia_zip <- function(url, expect, dir, work_dir, tries, keep_zips) {
  for (try in seq_len(tries)) {
    if (try > 1) Sys.sleep(5 * (try - 1)) # wait a little longer each time
    unlink(work_dir, recursive = TRUE)
    dir.create(work_dir)
    zip <- file.path(work_dir, basename(url))

    status <- tryCatch({
      utils::download.file(url, zip, mode = 'wb', quiet = TRUE)
      csvs <- utils::unzip(zip, exdir = file.path(work_dir, 'csv'), junkpaths = TRUE)
      if (!expect %in% basename(csvs)) {
        stop(expect, ' was not in the zip file')
      }
      csvs <- csvs[order(basename(csvs) == expect)]
      if (!all(file.rename(csvs, file.path(dir, basename(csvs))))) {
        stop('the unzipped files could not be moved into ', dir)
      }
      if (keep_zips) {
        dir.create(file.path(dir, '_zips'), showWarnings = FALSE)
        file.rename(zip, file.path(dir, '_zips', basename(zip)))
      }
      'ok'
    }
    , error   = function(e) paste('failed:', conditionMessage(e))
    , warning = function(w) paste('failed:', conditionMessage(w))
    )
    if (status == 'ok') break
  }
  status
}
