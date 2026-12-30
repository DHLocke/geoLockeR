test_that("fia_read() keeps identifiers as text and reads only the states asked for", {
  local_fia()
  plots <- fia_read("PLOT", "md")
  expect_equal(plots$CN, c("401", "402", "403", "404"))
  expect_type(plots$MEASYEAR, "double")
  expect_type(fia_read("POP_EVAL", 24)$EVALID, "character")
  expect_equal(fia_read("PLOT", "102401")$CN, "901")
})

test_that("fia_read() stacks states, and columns with mixed types become text", {
  local_fia()
  expect_message(plots <- fia_read("PLOT"), "all 2 states")
  expect_equal(nrow(plots), 5)
  expect_type(plots$MACRO_BREAKPOINT_DIA, "character")
  expect_type(plots$MEASYEAR, "double")
})

test_that("cols limits the columns, ignoring ones that do not exist", {
  local_fia()
  local_ufia()
  expect_named(fia_read("TREE", "MD", cols = c("CN", "DIA", "NOPE")), c("CN", "DIA"))
  expect_named(ufia_read("ID_TREE", cols = "CN"), "CN")
  # and is remembered separately from the whole table
  expect_gt(ncol(fia_read("TREE", "MD")), 2)
})

test_that("tables stay in memory until refreshed or cleared, and folders are kept apart", {
  dir <- local_ufia()
  ufia_read("ID_PLOT")
  write.csv(data.frame(CN = "new"), file.path(dir, "ID_PLOT.csv"), row.names = FALSE)
  expect_equal(nrow(ufia_read("ID_PLOT")), 3)
  expect_equal(ufia_read("ID_PLOT", refresh = TRUE)$CN, "new")

  write.csv(data.frame(CN = "newer"), file.path(dir, "ID_PLOT.csv"), row.names = FALSE)
  ufia_clear_cache()
  expect_equal(ufia_read("ID_PLOT")$CN, "newer")

  other <- withr::local_tempdir()
  write.csv(data.frame(CN = "other"), file.path(other, "ID_PLOT.csv"), row.names = FALSE)
  expect_equal(ufia_read("ID_PLOT", dir = other)$CN, "other")
})

test_that("missing files and unknown states are errors", {
  local_fia()
  local_ufia()
  expect_error(fia_read("PLOT", "VA"), "VA_PLOT")
  expect_error(fia_read("NOPE"), "NOPE")
  expect_error(fia_read("PLOT", 99), "Unknown state")
  expect_error(ufia_read("NOPE"), "NOPE")
})

test_that("a column that is empty for many rows is not read as logical", {
  dir <- withr::local_tempdir()
  readr::write_csv(data.frame(CN = 1:3000, x = c(rep(NA, 2999), 2.5)), file.path(dir, "SPARSE.csv"), na = "")
  expect_equal(ufia_read("SPARSE", dir = dir)$x[3000], 2.5)
})
