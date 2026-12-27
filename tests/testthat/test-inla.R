test_that("inla_compare() ranks the lowest WAIC first", {
  worse <- fake_inla(waic = 210, dic = 190)
  better <- fake_inla(waic = 200, dic = 195)

  out <- inla_compare(worse, better)
  expect_equal(out$model, c("better", "worse"))
  expect_equal(out$rank, c(1, 2))
  expect_equal(out$delta, c(0, 10))

  expect_equal(inla_compare(worse, better, rank_by = "dic")$model, c("worse", "better"))
})

test_that("inla_compare() ranks more than two models", {
  waic <- c(m1 = 230, m2 = 200, m3 = 220, m4 = 210, m5 = 200)
  models <- lapply(waic, \(x) fake_inla(waic = x))

  out <- with(models, inla_compare(m1, m2, m3, m4, m5))
  expect_equal(out$model, c("m2", "m5", "m4", "m3", "m1"))
  expect_equal(out$rank, c(1, 1, 3, 4, 5)) # ties share a rank
  expect_equal(out$delta, c(0, 0, 10, 20, 30))
  expect_equal(inla_compare(models), out)
})

test_that("inla_compare() ranks the highest marginal likelihood first", {
  out <- inla_compare(
      low = fake_inla(waic = 1, mlik = -60)
    , high = fake_inla(waic = 2, mlik = -50)
    , rank_by = "mlik"
  )
  expect_equal(out$model, c("high", "low"))
  expect_equal(out$delta, c(0, 10))
  expect_equal(out$mlik, c(-50, -60))
})

test_that("inla_compare() takes lists, with or without names", {
  a <- fake_inla(waic = 2)
  b <- fake_inla(waic = 1)
  expect_equal(inla_compare(list(a = a, b = b))$model, c("b", "a"))
  expect_equal(inla_compare(list(a, b))$model, c("model_2", "model_1"))
  expect_equal(inla_compare(a)$model, "a")
})

test_that("inla_compare() falls back when WAIC was not calculated", {
  a <- fake_inla(mlik = -60)
  b <- fake_inla(mlik = -50, waic = 100)
  expect_message(out <- inla_compare(a, b), "mlik")
  expect_equal(out$model, c("b", "a"))
  expect_true(is.na(out$waic[2]))
  expect_error(inla_compare(a, b, rank_by = "waic"), "not available")
})

test_that("inla_compare() rejects other models and warns about different data", {
  expect_error(inla_compare(lm(mpg ~ 1, mtcars)), "INLA")
  expect_error(inla_compare(), "at least one")
  expect_error(inla_compare(list()), "at least one")
  expect_warning(
    inla_compare(a = fake_inla(waic = 1, n = 32), b = fake_inla(waic = 2, n = 30))
    , "different numbers of observations"
  )
})

test_that("inla_table_hyper() converts precisions and swaps the limits", {
  model <- fake_inla(hyper = quantile_frame(
      c("Precision for the Gaussian observations", "Rho for id", "precision parameter for the beta observations")
    , median = c(4, 0.5, 9), lower = c(1, 0.1, 4), upper = c(16, 0.9, 16)
  ))

  out <- inla_table_hyper(model)
  expect_named(out, c("Hyperparameters", "median", "lower", "upper"))
  expect_equal(out$Hyperparameters[1], "SD for the Gaussian observations")
  expect_equal(unlist(out[1, -1], use.names = FALSE), c(0.5, 0.25, 1))
  expect_equal(out$median[2:3], c(0.5, 9)) # not precisions, unchanged

  raw <- inla_table_hyper(model, to_sd = FALSE)
  expect_equal(raw$Hyperparameters[1], "Precision for the Gaussian observations")
  expect_equal(unlist(raw[1, -1], use.names = FALSE), c(4, 1, 16))
})

test_that("inla_table_hyper() returns no rows without hyperparameters", {
  expect_equal(nrow(inla_table_hyper(fake_inla(hyper = data.frame()))), 0)
  expect_equal(nrow(inla_table_hyper(fake_inla())), 0)
})

test_that("fixed effects are exponentiated only when asked", {
  model <- fake_inla(fixed = quantile_frame(
    c("(Intercept)", "x"), median = c(0, 1), lower = c(-1, 0), upper = c(1, 2)
  ))

  expect_equal(inla_table_fe(model)$median, c(0, 1))
  out <- inla_table_fe(model, exponentiate = TRUE)
  expect_equal(out$median, round(exp(c(0, 1)), 3))
  expect_equal(out$lower, round(exp(c(-1, 0)), 3))
  expect_equal(out$upper, round(exp(c(1, 2)), 3))

  plain <- inla_plot_fe(model)
  expect_equal(plain$layers[[1]]$data$xintercept, 0)
  expect_equal(plain$data$`0.5quant`, c(0, 1))
  ratio <- inla_plot_fe(model, exponentiate = TRUE)
  expect_equal(ratio$layers[[1]]$data$xintercept, 1)
  expect_equal(ratio$data$`0.975quant`, exp(c(1, 2)))
  expect_no_error(ggplot2::ggplot_build(ratio))
})

test_that("inla_plot_fe() draws horizontal intervals with readable labels", {
  model <- fake_inla(fixed = quantile_frame(
    c("(Intercept)", "x"), median = c(0, 1), lower = c(-1, 0.5), upper = c(1, 2)
  ))
  expect_no_warning(built <- ggplot2::ggplot_build(inla_plot_fe(model)))
  bars <- ggplot2::layer_data(inla_plot_fe(model), 3)
  expect_equal(bars$xmin, c(-1, 0.5))
  expect_equal(bars$xmax, c(1, 2))
  expect_equal(as.numeric(bars$ymax - bars$ymin), c(0.5, 0.5))
  expect_match(inla_plot_fe(model)$labels$x, "95% credible interval")
  expect_match(inla_plot_fe(model, exponentiate = TRUE)$labels$x, "Exponentiated")
})

test_that("see_inla() lists only fitted models, where it is called", {
  model <- fake_inla()
  mesh <- structure(list(), class = "inla.mesh")
  number <- 1
  expect_equal(see_inla(), "model")
  expect_named(see_inla() |> mget(), "model")
  expect_identical(see_inla(new.env()), character(0))
  expect_warning(old <- get_inla(), "see_inla", class = "deprecatedWarning")
  expect_equal(old, "model")
})

test_that("everything works on models fit with INLA", {
  skip_on_cran()
  skip_if_not_installed("INLA")

  compute <- list(dic = TRUE, waic = TRUE)
  m1 <- INLA::inla(mpg ~ 1, data = mtcars, control.compute = compute)
  m2 <- INLA::inla(mpg ~ disp, data = mtcars, control.compute = compute)
  out <- inla_compare(m1, m2)
  expect_equal(out$model, c("m2", "m1"))
  expect_false(anyNA(out))

  hyper <- inla_table_hyper(m2)
  expect_equal(hyper$Hyperparameters, "SD for the Gaussian observations")
  expect_equal(hyper$median, sigma(lm(mpg ~ disp, mtcars)), tolerance = 0.1)

  m3 <- INLA::inla(am ~ mpg, data = mtcars, family = "binomial", Ntrials = 1)
  expect_equal(nrow(inla_table_hyper(m3)), 0)
  odds <- inla_table_fe(m3, exponentiate = TRUE)
  expect_equal(odds$median, exp(m3$summary.fixed$`0.5quant`), tolerance = 0.01)
})
