# INLA is not on CRAN, so most tests use small stand-ins with the parts of an
# INLA object that geoLockeR reads. Tests at the end of test-inla.R use real models.
fake_inla <- function(waic = NULL, dic = NULL, mlik = -50, n = 32, hyper = NULL, fixed = NULL) {
  model <- list(
      mlik = matrix(c(mlik, mlik + 0.1), ncol = 1, dimnames = list(
        c('log marginal-likelihood (integration)', 'log marginal-likelihood (Gaussian)'), NULL))
    , summary.hyperpar = hyper
    , summary.fixed = fixed
  )
  if (!is.null(waic)) model$waic <- list(waic = waic, p.eff = 2, local.waic = rep(waic / n, n))
  if (!is.null(dic)) model$dic <- list(dic = dic, p.eff = 3, local.dic = rep(dic / n, n))
  structure(model, class = 'inla')
}

quantile_frame <- function(rows, median, lower, upper) {
  data.frame(
      mean = median, sd = 1, `0.025quant` = lower, `0.5quant` = median
    , `0.975quant` = upper, mode = median, row.names = rows, check.names = FALSE
  )
}
