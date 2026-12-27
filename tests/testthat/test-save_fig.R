# a new, empty folder for each test
new_fig_dir <- function() {
  dir <- tempfile('figures')
  dir.create(dir)
  dir
}

# width and height in pixels, from the png file's header
png_size <- function(file) {
  header <- readBin(file, 'raw', n = 24)
  c(  sum(as.integer(header[17:20]) * 256^(3:0))
    , sum(as.integer(header[21:24]) * 256^(3:0)))
}

p <- ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg)) + ggplot2::geom_point()

test_that("save_fig() names the file with the prefix, name and date", {
  dir <- new_fig_dir()

  # allows for the date changing while the test runs
  before <- Sys.Date()
  save_fig(p, 'default', dir = dir)
  save_fig(p, 'plain', dir = dir, prefix = '')
  save_fig(p, 'numbered', dir = dir, prefix = '05b_')
  dates <- unique(c(before, Sys.Date()))

  files <- list.files(dir)
  expect_length(files, 3)
  expect_true(any(paste0('edit_thisdefault_', dates, '.png') %in% files))
  expect_true(any(paste0('plain_', dates, '.png') %in% files))
  expect_true(any(paste0('05b_numbered_', dates, '.png') %in% files))
})

test_that("save_fig() saves 6.5 x 5 inches at 300 dpi unless told otherwise", {
  dir <- new_fig_dir()
  save_fig(p, 'default', dir = dir)
  save_fig(p, 'custom', w = 4, h = 3, dir = dir)

  expect_equal(png_size(list.files(dir, 'default', full.names = TRUE)), c(1950, 1500))
  expect_equal(png_size(list.files(dir, 'custom', full.names = TRUE)), c(1200, 900))
})

test_that("save_fig() gives plots without a background a white one", {
  skip_if_not_installed('png')
  dir <- new_fig_dir()
  save_fig(p + ggplot2::theme_void(), 'void', dir = dir)

  corner <- png::readPNG(list.files(dir, full.names = TRUE))[1, 1, ]
  expect_true(all(corner == 1))
})

test_that("save_fig() returns the plot unchanged and visibly", {
  result <- withVisible(save_fig(p, 'returned', dir = new_fig_dir()))
  expect_identical(result$value, p)
  expect_true(result$visible)
})

test_that("save_fig() saves to the figures folder by default", {
  old <- setwd(new_fig_dir())
  on.exit(setwd(old))
  dir.create('figures')
  save_fig(p, 'default_folder')
  expect_length(list.files('figures', 'default_folder_'), 1)
})

test_that("save_fig() stops when the folder does not exist", {
  missing_dir <- tempfile('missing')
  expect_error(save_fig(p, 'x', dir = missing_dir), 'does not exist')
  expect_false(dir.exists(missing_dir))
})
