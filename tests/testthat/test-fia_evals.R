test_that("the evaluations are listed with their types", {
  local_fia()
  local_ufia()
  fia <- fia_evals("MD")
  expect_equal(fia$EVALID, c("242001", "242401", "242401"))
  expect_equal(fia$EVAL_TYPE, c("EXPVOL", "EXPVOL", "EXPCURR"))
  # one ends in Cur
  expect_equal(ufia_evals()$EVAL_TYPE, c("Curr", "Curr", "All", "Curr"))
})

test_that("the measurement years come from the plots", {
  local_fia()
  local_ufia()
  fia <- fia_eval_meas_year(c("242401", "242001"))
  fia <- fia[order(fia$EVALID), ]
  expect_equal(fia$MEAS_YEAR_MEDIAN, c(2018.5, 2020))
  expect_equal(fia$N_PLOTS, c(2, 4))

  urban <- ufia_eval_meas_year("CityMD2024Cur")
  expect_equal(c(urban$MEAS_YEAR_MIN, urban$MEAS_YEAR_MEDIAN, urban$MEAS_YEAR_MAX), c(2017, 2019, 2023))
  expect_equal(nrow(ufia_eval_meas_year()), 4)
})

test_that("the latest evaluation is chosen for each population", {
  local_fia()
  local_ufia()
  expect_equal(fia_select_evals("EXPVOL", states = c("MD", "DE"))$EVALID, c("102401", "242401"))
  expect_equal(ufia_select_evals("Curr")$EVALID, c("CityMD2024Cur", "MDUrbanAreas2024Curr"))
  expect_equal(ufia_select_evals("Curr", populations = "City")$EVALID, "CityMD2024Cur")
})

test_that("the closest evaluation is chosen, and ties go to the later one", {
  local_fia()
  local_ufia()
  closest <- function(...) fia_select_evals("EXPVOL", states = "MD", which = "closest", ...)$EVALID
  expect_equal(closest(target_year = 2021), "242001")
  expect_equal(closest(target_year = 2022), "242401")
  # the report years are 2020 and 2024, but the plots were measured around 2018.5 and 2020
  expect_equal(closest(target_year = 2021, match_on = "meas_year"), "242401")
  expect_equal(ufia_select_evals("Curr", "City", "closest", 2019)$EVALID, "CityMD2020Curr")
  expect_equal(acs_midyear(2023), 2021)
})

test_that("choices that match nothing are errors", {
  local_fia()
  local_ufia()
  expect_error(fia_select_evals(states = "MD", which = "closest"), "target_year")
  expect_error(ufia_select_evals(which = "closest"), "target_year")
  expect_error(fia_select_evals("NOPE", states = "MD"), "no evaluations of type")
  expect_error(fia_select_evals(populations = c("Maryland", "Marryland"), states = "MD"), "Marryland")
  expect_error(ufia_select_evals(populations = "Town"), "Town")
})
