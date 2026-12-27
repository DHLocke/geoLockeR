test_that("logit() converts proportions to log odds", {
  expect_equal(logit(c(0, 0.5, 0.75, 1, NA)), c(-Inf, 0, log(3), Inf, NA))
  expect_error(logit(1.1), "invalid proportions")
  expect_error(logit(-0.1), "invalid proportions")
})

test_that("inv_logit() reverses logit()", {
  p <- c(0, 0.01, 0.5, 0.99, 1, NA)
  expect_equal(inv_logit(logit(p)), p)
})

test_that("inv_logit() handles very large values", {
  expect_equal(inv_logit(c(-Inf, -1000, 0, 1000, Inf)), c(0, 0, 0.5, 1, 1))
})

test_that("%nin% is the opposite of %in%", {
  x <- c("a", "b", NA)
  expect_equal(x %nin% c("a", "z"), c(FALSE, TRUE, TRUE))
  expect_equal(x %nin% c("a", NA), c(FALSE, TRUE, FALSE))
  expect_equal(x %nin% character(0), c(TRUE, TRUE, TRUE))
  expect_equal(character(0) %nin% x, logical(0))
})
