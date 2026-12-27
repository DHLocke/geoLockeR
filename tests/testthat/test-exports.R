test_that("str_replace_many makes several replacements", {
  expect_equal(str_replace_many("del hello wor!d", "del " = "", "!" = "l"), "hello world")
  expect_error(str_replace_many("a", "b"), "must be named")
})

test_that("st_parallel matches the serial result", {
  skip_on_os("windows")
  square <- sf::st_polygon(list(rbind(c(0, 0), c(1, 0), c(1, 1), c(0, 1), c(0, 0))))
  pts <- sf::st_sf(id = 1:4, geometry = sf::st_sfc(lapply(1:4, function(i) sf::st_point(c(i, i) / 5))))
  poly <- sf::st_sf(name = "a", geometry = sf::st_sfc(square))
  out <- suppressWarnings(st_parallel(pts, sf::st_intersection, 2, poly))
  expect_equal(sort(out$id), 1:4)
})
