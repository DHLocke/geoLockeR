test_that("see_crs reports each sf object in the calling environment", {
  a <- sf::st_sf(geometry = sf::st_sfc(sf::st_point(c(0, 0)), crs = 4326))
  b <- sf::st_sf(geometry = sf::st_sfc(sf::st_point(c(0, 0))))
  not_spatial <- 1:3
  out <- see_crs()
  expect_equal(out$sf_dataset, c("a", "b"))
  expect_equal(out$epsg, c(4326L, NA))
})

test_that("see_crs returns an empty tibble when there is nothing to report", {
  out <- see_crs(new.env())
  expect_equal(nrow(out), 0)
  expect_named(out, c("sf_dataset", "epsg", "input", "Wkt"))
})

test_that("sp objects are reported by default but not with sf_or_all = 'sf'", {
  e <- new.env()
  e$p <- sp::SpatialPoints(cbind(0, 0))
  e$l <- sp::SpatialLines(list(sp::Lines(list(sp::Line(cbind(0:1, 0:1))), "1")))
  expect_equal(see_crs(e)$sf_dataset, c("l", "p"))
  expect_equal(nrow(see_crs(e, "sf")), 0)
})
