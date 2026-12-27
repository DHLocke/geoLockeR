test_that("pad_geoid() restores the leading zero", {
  expect_equal(pad_geoid(c(6037, 24510), "county"), c("06037", "24510"))
  expect_equal(pad_geoid(c(1, 24), "state"), c("01", "24"))
  expect_equal(pad_geoid(" 6037206031", "tract"), "06037206031")
  expect_equal(pad_geoid(60372060311, "block group"), "060372060311")
  expect_equal(pad_geoid(60372060311000, "block"), "060372060311000")
  expect_equal(pad_geoid(100000, "place"), "0100000") # not 1e+05
  expect_equal(pad_geoid(factor("6037"), "county"), "06037")
})

test_that("pad_geoid() allows two lost zeros for ZCTAs only", {
  expect_equal(pad_geoid(c(601, 2134), "zcta"), c("00601", "02134"))
  expect_warning(out <- pad_geoid(601, "county"), "cannot be a county")
  expect_equal(out, NA_character_)
})

test_that("pad_geoid() flags what it cannot repair", {
  bad <- c("060371", "37", "6O37", "-6037", "0037", "")
  expect_warning(out <- pad_geoid(c("6037", bad), "county"), "6 values")
  expect_equal(out, c("06037", rep(NA, 6)))
  expect_warning(out <- pad_geoid(c(6037, 1.5, -6037), "county", invalid = "check"))
  expect_equal(out, c("06037", "check", "check"))
})

test_that("pad_geoid() keeps missing values and checks the level", {
  expect_no_warning(out <- pad_geoid(c(NA, 6037), "county", invalid = "check"))
  expect_equal(out, c(NA, "06037"))
  expect_equal(pad_geoid(character(), "county"), character())
  expect_error(pad_geoid(6037, "city"), "must be one of")
})
