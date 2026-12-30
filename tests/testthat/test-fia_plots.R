test_that("fia_plots() has one row per plot, with its stratum", {
  local_fia()
  plots <- fia_plots(fia_select_evals("EXPVOL", states = "MD"))
  expect_equal(plots$PLT_CN, c("401", "402", "403", "404"))
  expect_equal(unique(plots$SOURCE), "standard")
  expect_equal(plots$STRATUM_WEIGHT, c(0.6, 0.6, 0.4, 0.4))
  expect_equal(plots$STRATUM_ACRES, c(600, 600, 400, 400))
  expect_equal(unique(plots$ESTN_UNIT_NAME), "1: Central")
  expect_equal(plots$COUNTYNM[4], "Baltimore city")
  expect_false("COUNTYNM" %in% names(fia_plots("242401", decode = FALSE)))
})

test_that("ufia_plots() has one row per plot for each evaluation", {
  local_ufia()
  plots <- ufia_plots(ufia_select_evals("Curr"))
  expect_equal(nrow(plots), 6)
  expect_equal(unique(plots$SOURCE), "urban")
  expect_equal(as.vector(table(plots$POPULATION_NAME)), c(3L, 3L))

  every_plot <- ufia_plots()
  expect_equal(nrow(every_plot), 3)
  expect_false("EVALID" %in% names(every_plot))
})

test_that("an EVALID that does not exist is an error", {
  local_fia()
  local_ufia()
  expect_error(fia_plots(c("242401", "249901")), "249901")
  expect_error(ufia_plots(c("CityMD2024Cur", "nope")), "nope")
})

test_that("joins are reported when verbose, and stop when a key repeats", {
  child <- data.frame(id = 1:2, CND_CN = "1")
  parent <- data.frame(CND_CN = c("1", "1"), z = 1:2)
  expect_error(join_parent(child, parent, "CND_CN"), class = "dplyr_error_join_relationship_many_to_one")

  skip_if_not_installed("tidylog")
  local_ufia()
  expect_message(ufia_plots("CityMD2024Cur", verbose = TRUE), "evaluation frame -> ID_PLOT")
  expect_silent(ufia_plots("CityMD2024Cur", verbose = FALSE))
})
