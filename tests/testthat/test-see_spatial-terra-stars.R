test_that("see_spatial() finds terra and stars objects", {
  skip_if_not_installed("raster")
  skip_if_not_installed("terra")
  skip_if_not_installed("stars")

  env <- new.env()
  tif <- system.file("raster/elev.tif", package = "spData")
  env$a_raster <- raster::raster(tif)
  env$a_sf <- sf::st_sf(geometry = sf::st_sfc(sf::st_point(c(0, 0)), crs = 4326))
  env$a_spat_raster <- terra::rast(tif)
  env$a_spat_vector <- terra::vect(env$a_sf)
  env$a_stars <- stars::read_stars(tif)
  env$a_stars_proxy <- stars::read_stars(tif, proxy = TRUE)
  env$not_spatial <- mtcars

  expect_setequal(see_spatial(env), setdiff(ls(env), "not_spatial"))
})
