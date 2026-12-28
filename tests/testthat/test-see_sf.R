test_that("see_sf() lists only sf objects where it is called", {
  a <- sf::st_sf(geometry = sf::st_sfc(sf::st_point(c(0, 0))))
  not_spatial <- 1:3
  expect_equal(see_sf(), "a")
  expect_equal(see_spatial(), "a")
  expect_length(see_sf(new.env()), 0)
  expect_length(see_spatial(new.env()), 0)
})

test_that("see_spatial() also finds sp and raster objects", {
  skip_if_not_installed("sp")
  skip_if_not_installed("raster")

  e <- new.env()
  e$pts <- sp::SpatialPoints(cbind(0, 0))
  e$ras <- raster::raster(nrows = 2, ncols = 2)
  e$stack <- raster::stack(e$ras, e$ras)
  e$brick <- raster::brick(e$stack)
  e$grid <- sp::SpatialGrid(sp::GridTopology(c(0, 0), c(1, 1), c(2, 2)))
  expect_setequal(see_spatial(e), c("pts", "ras", "stack", "brick", "grid"))
  expect_equal(nrow(see_crs(e)), 5)
  expect_length(see_sf(e), 0)
})
