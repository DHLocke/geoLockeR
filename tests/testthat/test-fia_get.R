# A pretend DataMart in a temporary folder, so the tests need no internet.
# Each zip holds small CSVs with one column, `from`, naming the zip.
local_datamart <- function(env = parent.frame()) {
  skip_if(Sys.which("zip") == "", "zip is not installed")
  root <- normalizePath(withr::local_tempdir(.local_envir = env), winslash = "/")

  add_zip <- function(name, csvs) {
    files <- file.path(withr::local_tempdir(), csvs)
    for (f in files) write.csv(data.frame(from = name), f, row.names = FALSE)
    utils::zip(file.path(root, paste0(name, ".zip")), files, flags = "-jq")
  }
  add_zip("FIADB_REFERENCE", c("REF_SPECIES.csv", "REF_FOREST_TYPE.csv"))
  add_zip("RI_PLOT", "RI_PLOT.csv")
  add_zip("RI_TREE", "RI_TREE.csv")
  add_zip("RI", c("RI_PLOT.csv", "RI_TREE.csv", "RI_BOUNDARY.csv"))
  add_zip("CT_PLOT", "wrong_name.csv")
  add_zip("FIADB_URBAN_ENTIRE_CSV", c("ID_PLOT.csv", "ID_TREE.csv"))
  writeLines("<html>an error page</html>", file.path(root, "DE_PLOT.zip"))

  paste0(if (.Platform$OS.type == "windows") "file:///" else "file://", root)
}

quietly <- function(...) suppressMessages(fia_get(..., tries = 1))

test_that("fia_get() downloads, unzips, and logs the tables asked for", {
  url <- local_datamart()
  dir <- file.path(withr::local_tempdir(), "new", "FIADB_CSV")

  out <- quietly("ri", tables = c("plot", "TREE"), dir = dir, base_url = url)
  expect_equal(out$name, c("FIADB_REFERENCE", "RI_PLOT", "RI_TREE"))
  expect_equal(out$status, rep("ok", 3))
  # no zips or unfinished files are left behind
  expect_setequal(
    list.files(dir, all.files = TRUE, no.. = TRUE),
    c("REF_SPECIES.csv", "REF_FOREST_TYPE.csv", "RI_PLOT.csv", "RI_TREE.csv", "_download_log.csv")
  )
  expect_equal(read.csv(file.path(dir, "_download_log.csv"))$status, rep("ok", 3))
})

test_that("fia_get() skips files that are already there and keeps their log entries", {
  url <- local_datamart()
  dir <- withr::local_tempdir()
  quietly("RI", "PLOT", dir, reference = FALSE, base_url = url)
  writeLines("mine", file.path(dir, "RI_PLOT.csv"))

  out <- quietly("RI", c("PLOT", "TREE"), dir, reference = FALSE, base_url = url)
  expect_equal(out$status, c("skipped", "ok"))
  expect_equal(readLines(file.path(dir, "RI_PLOT.csv")), "mine")
  expect_equal(read.csv(file.path(dir, "_download_log.csv"))$status, c("ok", "ok"))
})

test_that("fia_get() still gets every table when some are already there", {
  url <- local_datamart()
  dir <- withr::local_tempdir()
  quietly("RI", "PLOT", dir, reference = FALSE, base_url = url)

  expect_equal(quietly("RI", "all", dir, reference = FALSE, base_url = url)$status, "ok")
  expect_true(file.exists(file.path(dir, "RI_BOUNDARY.csv")))
  expect_equal(quietly("RI", "all", dir, reference = FALSE, base_url = url)$status, "skipped")
})

test_that("fia_get() warns about failures, carries on, and leaves no partial files", {
  url <- local_datamart()
  dir <- withr::local_tempdir()
  # DE is an error page, CT holds the wrong file, and VT is missing
  expect_warning(
    out <- quietly(c("DE", "CT", "VT", "RI"), "PLOT", dir, reference = FALSE, base_url = url),
    "3 files could not be downloaded: DE_PLOT, CT_PLOT, and VT_PLOT"
  )
  expect_equal(startsWith(out$status, "failed: "), c(TRUE, TRUE, TRUE, FALSE))
  expect_setequal(list.files(dir), c("RI_PLOT.csv", "_download_log.csv"))
})

test_that("fia_get() keeps the zips when asked and restores the timeout", {
  url <- local_datamart()
  dir <- withr::local_tempdir()
  withr::local_options(timeout = 77)
  quietly("RI", "PLOT", dir, reference = FALSE, keep_zips = TRUE, base_url = url)
  expect_equal(list.files(file.path(dir, "_zips")), "RI_PLOT.zip")
  expect_equal(getOption("timeout"), 77)
})

test_that("fia_get() asks for 16 core tables in each of 27 states by default", {
  dir <- withr::local_tempdir()
  states <- eval(formals(fia_get)$states)
  expect_length(unique(states), 27)

  # put one state's core tables in place, so nothing is downloaded
  core <- c(
    "PLOT", "COND", "SUBPLOT", "SUBP_COND", "TREE", "SEEDLING", "SITETREE",
    "POP_EVAL", "POP_EVAL_GRP", "POP_EVAL_TYP", "POP_ESTN_UNIT", "POP_STRATUM",
    "POP_PLOT_STRATUM_ASSGN", "SURVEY", "COUNTY", "PLOTGEOM"
  )
  file.create(file.path(dir, paste0("RI_", core, ".csv")))
  out <- quietly("RI", dir = dir, reference = FALSE)
  expect_equal(out$name, paste0("RI_", core))
  expect_equal(out$status, rep("skipped", 16))
})

test_that("fia_get() stops for DC and for state names", {
  dir <- file.path(withr::local_tempdir(), "none")
  expect_error(fia_get("DC", dir = dir), "no standard FIA files for DC")
  expect_error(fia_get("Maryland", dir = dir), "two-letter")
  expect_false(dir.exists(dir))
})

quiet_urban <- function(...) suppressMessages(ufia_get(..., tries = 1))

test_that("ufia_get() downloads and unzips the urban tables, into one folder", {
  url <- file.path(local_datamart(), "FIADB_URBAN_ENTIRE_CSV.zip")
  dir <- file.path(withr::local_tempdir(), "urban")
  out <- quiet_urban(dir, url = url)
  expect_equal(out$status, "ok")
  expect_setequal(list.files(dir, all.files = TRUE, no.. = TRUE), c("ID_PLOT.csv", "ID_TREE.csv"))
  expect_equal(read.csv(file.path(dir, "ID_TREE.csv"))$from, "FIADB_URBAN_ENTIRE_CSV")
})

test_that("ufia_get() leaves tables alone unless told to overwrite", {
  url <- file.path(local_datamart(), "FIADB_URBAN_ENTIRE_CSV.zip")
  dir <- withr::local_tempdir()
  write.csv(data.frame(from = "old"), file.path(dir, "ID_PLOT.csv"), row.names = FALSE)

  expect_equal(quiet_urban(dir = dir)$status, "skipped")
  expect_equal(read.csv(file.path(dir, "ID_PLOT.csv"))$from, "old")

  expect_equal(quiet_urban(dir, url = url, overwrite = TRUE, keep_zips = TRUE)$status, "ok")
  expect_equal(read.csv(file.path(dir, "ID_PLOT.csv"))$from, "FIADB_URBAN_ENTIRE_CSV")
  expect_equal(list.files(file.path(dir, "_zips")), "FIADB_URBAN_ENTIRE_CSV.zip")
})

test_that("ufia_get() keeps the old tables when a download fails", {
  root <- local_datamart()
  dir <- withr::local_tempdir()
  writeLines("old", file.path(dir, "ID_PLOT.csv"))
  # missing, an error page, and the wrong zip
  for (zip in c("NOPE.zip", "DE_PLOT.zip", "RI.zip")) {
    expect_warning(out <- quiet_urban(dir, url = file.path(root, zip), overwrite = TRUE), "could not be downloaded")
    expect_match(out$status, "^failed: ")
    expect_equal(list.files(dir, all.files = TRUE, no.. = TRUE), "ID_PLOT.csv")
  }
  expect_equal(readLines(file.path(dir, "ID_PLOT.csv")), "old")
})
