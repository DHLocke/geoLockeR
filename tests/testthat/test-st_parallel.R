skip_on_os("windows")

pts <- sf::st_sf(
    id = 1:10
  , geometry = sf::st_sfc(lapply(1:10, function(i) sf::st_point(c(i, 0))), crs = 32618)
)
target <- pts[c(1, 10), ]

test_that("st_parallel() keeps sf results in their original order", {
  # 10 rows do not divide evenly by 3
  out <- suppressWarnings(st_parallel(pts, sf::st_buffer, 3, dist = 1))
  expect_s3_class(out, "sf")
  expect_equal(out$id, 1:10)
  expect_equal(out, sf::st_buffer(pts, dist = 1), ignore_attr = "row.names")
})

test_that("st_parallel() combines matrices, with their units", {
  expect_equal(st_parallel(pts, sf::st_distance, 2, target), sf::st_distance(pts, target))
  expect_equal(st_parallel(pts, sf::st_coordinates, 3), sf::st_coordinates(pts), ignore_attr = TRUE)
})

test_that("st_parallel() combines geometries and lists", {
  expect_length(st_parallel(pts, sf::st_union, 2), 1)
  out <- st_parallel(pts, sf::st_intersects, 3, target)
  expect_equal(lengths(out), lengths(sf::st_intersects(pts, target)))
})

test_that("st_parallel() works on tibbles and with more cores than rows", {
  tbl <- sf::st_as_sf(tibble::as_tibble(pts))
  expect_equal(st_parallel(tbl, sf::st_buffer, 2, dist = 1)$id, 1:10)
  expect_equal(st_parallel(pts[1:2, ], sf::st_buffer, 3, dist = 1)$id, 1:2)
})

test_that("st_parallel() reports the error from sf_func", {
  expect_error(suppressWarnings(st_parallel(pts, function(x) stop("oh no"), 2)), "oh no")
})
