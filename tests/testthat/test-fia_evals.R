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
