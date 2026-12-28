point <- function(crs, x = -76.6, y = 39.3) {
  sf::st_sf(id = 1, geometry = sf::st_sfc(sf::st_point(c(x, y)), crs = crs))
}
wgs84  <- point(4326)
nad83  <- point(4269)
utm    <- point(26918, 362000, 4351000)
no_crs <- point(sf::NA_crs_)

test_that("match_crs() does what st_transform() with st_crs() does", {
  layers <- suppressMessages(match_crs(wgs84, nad83, to = utm))
  expect_named(layers, c("wgs84", "nad83"))
  expect_equal(layers$wgs84, sf::st_transform(wgs84, sf::st_crs(utm)))
  expect_equal(layers$nad83, sf::st_transform(nad83, sf::st_crs(utm)))
})

test_that("layers that already match are not changed", {
  layers <- suppressMessages(match_crs(wgs84, utm, to = utm))
  expect_identical(layers$utm, utm)
})

test_that("the report says what happened to each layer", {
  expect_message(match_crs(wgs84, utm, to = utm), "Matching to NAD83 / UTM zone 18N \\(EPSG:26918\\)")
  expect_message(match_crs(wgs84, utm, to = utm), "wgs84: transformed from WGS 84 \\(EPSG:4326\\)")
  expect_message(match_crs(wgs84, utm, to = utm), "utm: already matched")
  expect_message(match_crs("{odd}" = wgs84, to = utm), "{odd}: transformed", fixed = TRUE)
})

test_that("to can be a code, a CRS, or a custom projection", {
  expected <- sf::st_transform(wgs84, 26918)
  expect_equal(suppressMessages(match_crs(wgs84, to = 26918))$wgs84, expected)
  expect_equal(suppressMessages(match_crs(wgs84, to = sf::st_crs(26918)))$wgs84, expected)

  custom <- "+proj=laea +lat_0=39 +lon_0=-76 +datum=WGS84"
  layers <- suppressMessages(match_crs(wgs84, to = custom))
  expect_true(sf::st_crs(layers$wgs84) == sf::st_crs(custom))
  expect_message(match_crs(wgs84, to = custom), "Matching to an unnamed CRS")
})

test_that("to can be a raster", {
  skip_if_not_installed("raster")

  tif <- system.file("raster/elev.tif", package = "spData")
  expected <- sf::st_transform(utm, 4326)
  expect_equal(suppressMessages(match_crs(utm, to = raster::raster(tif)))$utm, expected, ignore_attr = TRUE)

  skip_if_not_installed("terra")
  expect_equal(suppressMessages(match_crs(utm, to = terra::rast(tif)))$utm, expected, ignore_attr = TRUE)
  skip_if_not_installed("stars")
  expect_equal(suppressMessages(match_crs(utm, to = stars::read_stars(tif)))$utm, expected, ignore_attr = TRUE)
})

test_that("lists and geometry columns work", {
  layers <- suppressMessages(match_crs(list(a = wgs84, nad83), to = utm))
  expect_named(layers, c("a", "layer_2"))

  geometry <- sf::st_geometry(wgs84)
  layers <- suppressMessages(match_crs(geometry, to = utm))
  expect_equal(layers$geometry, sf::st_transform(geometry, 26918))
})

test_that("problems are explained", {
  expect_error(match_crs(wgs84, no_crs, to = utm), "no_crs.*has no CRS")
  expect_error(match_crs(wgs84, to = no_crs), "has no CRS to match")
  expect_error(match_crs(wgs84, utm), "Supply `to`")
  expect_error(match_crs(to = utm), "at least one layer")
  expect_error(match_crs(wgs84, mtcars, to = utm), "mtcars.*is not")
})

test_that("the names from see_sf() can be piped in, without the to layer", {
  tracts <- utm
  trees  <- wgs84
  roads  <- nad83
  other  <- mtcars

  layers <- suppressMessages(see_sf() |> match_crs(to = tracts))
  expect_setequal(names(layers), c("trees", "roads"))
  expect_equal(layers, suppressMessages(match_crs(roads, trees, to = tracts)))

  # nothing is left out when to is a code
  layers <- suppressMessages(see_sf() |> match_crs(to = 26918))
  expect_setequal(names(layers), c("trees", "roads", "tracts"))
})

test_that("see_spatial() can be piped in, skipping what is not sf", {
  skip_if_not_installed("raster")

  tif <- system.file("raster/elev.tif", package = "spData")
  trees <- utm
  elev  <- raster::raster(tif)
  slope <- raster::raster(tif)

  expect_message(layers <- see_spatial() |> match_crs(to = elev), "slope: skipped, not an sf layer")
  expect_named(layers, "trees")
  expect_equal(layers$trees, sf::st_transform(utm, 4326), ignore_attr = TRUE)
})

test_that("piping names explains problems", {
  tracts <- utm
  expect_error(see_sf() |> match_crs(to = tracts), "no sf layers to match, other than tracts")
  expect_error(see_sf(new.env()) |> match_crs(to = tracts), "not in memory until you load them")
  expect_error(match_crs(list(mtcars), to = 26918), "no sf layers to match\\.")
  expect_error("not_here" |> match_crs(to = tracts), "Cannot find.*not_here")

  unknown <- no_crs
  expect_error(see_sf() |> match_crs(to = tracts), "unknown.*has no CRS")
})

test_that("lists that contain sf layers work, skipping anything else", {
  layers <- list(trees = wgs84, table = mtcars, roads = nad83)
  expected <- list(trees = sf::st_transform(wgs84, 26918), roads = sf::st_transform(nad83, 26918))

  expect_message(out <- match_crs(layers, to = utm), "table: skipped, not an sf layer")
  expect_equal(out, expected)
  expect_equal(suppressMessages(layers |> match_crs(to = utm)), expected)

  # the output can be matched again
  back <- suppressMessages(out |> match_crs(to = 4326))
  expect_equal(sf::st_crs(back$trees), sf::st_crs(4326))
})

test_that("layers, lists, and names can be combined", {
  in_memory <- wgs84
  out <- suppressMessages(match_crs(nad83, list(a = wgs84, utm), "in_memory", to = utm))
  expect_named(out, c("nad83", "a", "layer_3", "in_memory"))
  expect_true(all(purrr::map_lgl(out, \(x) sf::st_crs(x) == sf::st_crs(utm))))
})
