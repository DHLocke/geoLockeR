#' save a plot as a dated png
#'
#' @description
#' Saves a ggplot to a folder with a standard size, resolution, white background, and today's date in the file name, then returns the plot. The file name is built as `prefix`, `name`, `_`, the date as YYYY-MM-DD, and `.png`. Saving the same `name` again on the same day overwrites the earlier file; saving it on another day makes a new one.
#'
#' @param p a plot made with ggplot2
#' @param name a string describing the figure, used in the file name. Leave off the date and the file extension, they are added.
#' @param w width in inches, 6.5 by default
#' @param h height in inches, 5 by default
#' @param dir the folder to save into, `'figures'` in the working directory by default. It must already exist, see [set_up_dirs()].
#' @param prefix a string added to the start of the file name, such as the number of the script that makes the figure. Used exactly as typed, so include any separator, like `'05b_'`. The default, `'edit_this'`, is a reminder to set your own; use `''` for no prefix.
#'
#' @return the plot `p`, unchanged, so it still prints and can be piped onward.
#' @export
#'
#' @seealso [set_up_dirs()] for making the figures folder and [ggplot2::ggsave()], which does the saving.
#' @examples
#' # a temporary folder for this example, use your project's figures folder instead
#' fig_dir <- file.path(tempdir(), 'figures')
#' dir.create(fig_dir, showWarnings = FALSE)
#'
#' p <- ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg)) + ggplot2::geom_point()
#'
#' # saves the plot and shows it
#' save_fig(p, 'weight_by_mpg', dir = fig_dir, prefix = '')
#'
#' # label figures with the script that made them, and change the size
#' save_fig(p, 'weight_by_mpg', w = 6, h = 6, dir = fig_dir, prefix = '05b_')
#'
#' list.files(fig_dir)
save_fig <- function(p, name, w = 6.5, h = 5, dir = 'figures', prefix = 'edit_this') {
  if (!dir.exists(dir)) {
    stop("The folder '", dir, "' does not exist. Create it first, or set `dir` to a folder that does.", call. = FALSE)
  }

  ggplot2::ggsave(
      file.path(dir, paste0(prefix, name, '_', Sys.Date(), '.png'))
    , p
    , width  = w
    , height = h
    , units  = 'in'
    , dpi    = 300
    , bg     = 'white'
  )
  p
}
