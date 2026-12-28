# save a plot as a dated png

Saves a ggplot to a folder with a standard size, resolution, white
background, and today's date in the file name, then returns the plot.
The file name is built as `prefix`, `name`, `_`, the date as YYYY-MM-DD,
and `.png`. Saving the same `name` again on the same day overwrites the
earlier file; saving it on another day makes a new one.

## Usage

``` r
save_fig(p, name, w = 6.5, h = 5, dir = "figures", prefix = "edit_this")
```

## Arguments

- p:

  a plot made with ggplot2

- name:

  a string describing the figure, used in the file name. Leave off the
  date and the file extension, they are added.

- w:

  width in inches, 6.5 by default

- h:

  height in inches, 5 by default

- dir:

  the folder to save into, `'figures'` in the working directory by
  default. It must already exist, see
  [`set_up_dirs()`](https://dhlocke.github.io/geoLockeR/reference/set_up_dirs.md).

- prefix:

  a string added to the start of the file name, such as the number of
  the script that makes the figure. Used exactly as typed, so include
  any separator, like `'05b_'`. The default, `'edit_this'`, is a
  reminder to set your own; use `''` for no prefix.

## Value

the plot `p`, unchanged, so it still prints and can be piped onward.

## See also

[`set_up_dirs()`](https://dhlocke.github.io/geoLockeR/reference/set_up_dirs.md)
for making the figures folder and
[`ggplot2::ggsave()`](https://ggplot2.tidyverse.org/reference/ggsave.html),
which does the saving.

## Examples

``` r
# a temporary folder for this example, use your project's figures folder instead
fig_dir <- file.path(tempdir(), 'figures')
dir.create(fig_dir, showWarnings = FALSE)

p <- ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg)) + ggplot2::geom_point()

# saves the plot and shows it
save_fig(p, 'weight_by_mpg', dir = fig_dir, prefix = '')


# label figures with the script that made them, and change the size
save_fig(p, 'weight_by_mpg', w = 6, h = 6, dir = fig_dir, prefix = '05b_')


list.files(fig_dir)
#> [1] "05b_weight_by_mpg_2026-12-28.png" "weight_by_mpg_2026-12-28.png"    
```
