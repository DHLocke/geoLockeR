# Run before the examples when the website is built.
# data() loads into the global environment, but pkgdown runs examples in their own
# environment, so see_sf(), see_crs(), and see_spatial() would not find the layers.
# This version loads the data where the example is running.
data <- function(..., envir = parent.frame()) utils::data(..., envir = envir)
