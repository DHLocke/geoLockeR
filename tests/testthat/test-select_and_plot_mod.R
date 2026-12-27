skip_if_not_installed("performance")
skip_if_not_installed("ggeffects")
skip_if_not_installed("insight")

set.seed(1)
d <- data.frame(
    state = factor(sample(c("MD", "PA", "VA"), 300, replace = TRUE))
  , urban = factor(sample(c("low", "high"), 300, replace = TRUE))
  , income = rnorm(300)
)
d$canopy <- as.integer(d$state) + as.integer(d$urban) + 2 * d$income + rnorm(300)

null  <- lm(canopy ~ 1, data = d)
one   <- lm(canopy ~ state, data = d)
two   <- lm(canopy ~ state + urban, data = d)
best  <- lm(canopy ~ state + urban + income, data = d)

# hides the printed summary
run <- function(...) {
  graph <- NULL
  utils::capture.output(graph <- select_and_plot_mod(...))
  graph
}

test_that("the best model is found wherever it is in the list", {
  expect_message(run(best, one), "Best of 2 models: best")
  expect_message(run(one, two, best), "Best of 3 models: best")
  expect_message(run(null, best, one, two), "Best of 4 models: best")
  expect_message(run(list(a = one, b = best)), "models: b")
  expect_message(run(list(one, best)), "models: model_2")
})

test_that("the default terms are the best model's first two predictors", {
  graph <- suppressMessages(run(one, best))
  expect_s3_class(graph, "ggplot")
  expect_setequal(as.character(graph$data$group), c("low", "high"))
  expect_equal(nrow(graph$data), 6) # 3 states by 2 urban levels

  only_one <- suppressMessages(run(null, one))
  expect_equal(nrow(only_one$data), 3)
})

test_that("terms can be chosen", {
  graph <- suppressMessages(run(one, best, terms = "urban"))
  expect_equal(nrow(graph$data), 2)

  graph <- suppressMessages(run(one, best, terms = c("income [-1, 0, 1]", "state")))
  expect_setequal(graph$data$x, c(-1, 0, 1))
  expect_equal(nrow(graph$data), 9)
})

test_that("the summary of the best model is printed", {
  out <- utils::capture.output(suppressMessages(select_and_plot_mod(one, best)))
  expect_true(any(grepl("^income", out)))
})

test_that("problems are explained", {
  expect_error(run(best), "at least two")
  expect_error(suppressMessages(run(one, best, terms = "soil")), "not in the best model")
  noise <- data.frame(y = c(d$canopy))
  expect_error(suppressMessages(run(null, lm(y ~ 1, noise))), "no predictors")
})
