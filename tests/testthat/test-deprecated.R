test_that("temperature conversions are right under their new names", {
  expect_equal(fahr_to_cel(c(32, 212, -40)), c(0, 100, -40))
  expect_equal(cel_to_fahr(c(0, 100, -40)), c(32, 212, -40))
})

test_that("old names warn and return the same result as the new ones", {
  expect_warning(x <- to_cel(212), "fahr_to_cel", class = "deprecatedWarning")
  expect_equal(x, fahr_to_cel(212))
  expect_warning(x <- to_fahr(100), "cel_to_fahr", class = "deprecatedWarning")
  expect_equal(x, cel_to_fahr(100))
  expect_warning(x <- get_inla(), "see_inla", class = "deprecatedWarning")
  expect_equal(x, see_inla())
})

test_that("get_crs still looks in the environment it is called from", {
  a <- sf::st_sf(geometry = sf::st_sfc(sf::st_point(c(0, 0)), crs = 4326))
  expect_warning(x <- get_crs(), "see_crs", class = "deprecatedWarning")
  expect_equal(x$sf_dataset, "a")
  expect_equal(x, see_crs())
  expect_warning(x <- get_crs(sf_or_all = "sf"), class = "deprecatedWarning")
  expect_equal(x$sf_dataset, "a")
})
