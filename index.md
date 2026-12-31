# geoLockeR

geoLockeR is a safe place to keep miscellaneous functions for reuse.

The purpose of this package is to bundle potentially useful homemade
functions currently scattered across the author’s local hard drive in
unrelated projects into well-documented code for reuse by others. This
is also an opportunity to build package development skills. This package
is a work in progress, feedback is welcomed and encouraged!

## Installation

You can install the development version of geoLockeR from
[GitHub](https://github.com/) with:

``` r

# install.packages("devtools")
devtools::install_github("DHLocke/geoLockeR")
```

## Dependencies

This package relies heavily on:

- The [`tidyverse`](http://tidyverse.org/) packages, namely `dplyr`,
  `purrr`, `stringr`, `readr`, `tibble`, and `ggplot2`
- The [`sf`](https://github.com/r-spatial/sf) for spatial data handling
  and [`spData`](https://jakubnowosad.com/spData/) packages spatial data
  in examples.
- There are functions for graphing and extracting tables from model
  objects created by the [`INLA`](https://www.r-inla.org/) package.
- The
  [`parallel`](https://stat.ethz.ch/R-manual/R-devel/library/parallel/doc/parallel.pdf)
  is used for the
  [st_parallel()](https://github.com/DHLocke/geoLockeR/blob/main/R/st_parallel.R)
  function which takes any [`sf`](https://github.com/r-spatial/sf)
  function and parallelizes them, to process large jobs faster over
  multiple cores.
- Some packages are only needed for certain functions: `INLA` for the
  INLA functions, and `performance`, `ggeffects`, and `insight` for
  [select_and_plot_mod()](https://github.com/DHLocke/geoLockeR/blob/main/R/select_and_plot_mod.R).
  The Urban FIA and FIA functions report on each join when `tidylog` is
  installed.

## Families of functions

right now there are six main groups of interrelated functions, in no
particular order

1.  **Spatial Support:** functions including
    [see_sf()](https://github.com/DHLocke/geoLockeR/blob/main/R/see_sf.R)
    and
    [see_spatial()](https://github.com/DHLocke/geoLockeR/blob/main/R/see_spatial.R)
    identify sf, and sf, sp, raster, terra, and/or stars objects in
    memory, respectively.
    [see_crs()](https://github.com/DHLocke/geoLockeR/blob/main/R/see_crs.R)
    reports the coordinate reference system (CRS) of each one. The
    [st_parallel()](https://github.com/DHLocke/geoLockeR/blob/main/R/st_parallel.R)
    parallelizes any st\_\* function in the sf package to take advantage
    of multi-core processing for large jobs. This is especially useful
    for overlay operations like st_intersection.
    [match_crs()](https://github.com/DHLocke/geoLockeR/blob/main/R/match_crs.R)
    puts several layers in the same CRS, like st_transform() with
    st_crs() for many layers at once. Pipe in see_sf() to match every
    layer in memory: `see_sf() |> match_crs(to = tracts)`.

2.  **INLA Support:** functions including
    [see_inla()](https://github.com/DHLocke/geoLockeR/blob/main/R/see_inla.R),
    [inla_plot_fe()](https://github.com/DHLocke/geoLockeR/blob/main/R/inla_plot_fe.R),
    and
    [inla_table_fe()](https://github.com/DHLocke/geoLockeR/blob/main/R/inla_table_fe.R)
    for accessing and prying information out of objects created by the
    [`INLA`](https://www.r-inla.org/) package. INLA (Integrated Nested
    Laplace Approximation) is a method for approximate Bayesian
    inference. It uses calculus instead of Markov Chain Monte Carlo
    methods. The resultant model objects are densely-packed list
    objects, and these functions make handling and extracting summaries
    more user-friendly. see_inla() lists the fitted models in memory.
    inla_plot_fe() and inla_table_fe() show fixed effects, or odds and
    rate ratios with `exponentiate = TRUE`.
    [inla_table_hyper()](https://github.com/DHLocke/geoLockeR/blob/main/R/inla_table_hyper.R)
    makes a table of hyperparameters, with precisions converted to
    standard deviations, and
    [inla_compare()](https://github.com/DHLocke/geoLockeR/blob/main/R/inla_compare.R)
    ranks models by WAIC, DIC, or marginal likelihood.

3.  **Urban FIA and FIA:** These functions are designed for working with
    [Urban Forest Inventory and Analysis (Urban
    FIA)](https://research.fs.usda.gov/programs/urbanfia) and [Forest
    Inventory and Analysis
    (FIA)](https://research.fs.usda.gov/programs/fia) data from the US
    Forest Service, and for integrating the two. The
    [`rFIA`](https://github.com/doserjef/rFIA) package ([Stanke et
    al. 2020](https://research.fs.usda.gov/treesearch/59521)) already
    works with FIA data. These functions focus on Urban FIA and its
    comparability with FIA. Names that start with `ufia_` are for Urban
    FIA, and names that start with `fia_` are for FIA.

    The functions are organized around these steps:

    1.  downloading tables, with
        [ufia_get()](https://github.com/DHLocke/geoLockeR/blob/main/R/fia_get.R)
        and
        [fia_get()](https://github.com/DHLocke/geoLockeR/blob/main/R/fia_get.R)
    2.  checking which evaluations exist and when plots were measured,
        with
        [ufia_evals()](https://github.com/DHLocke/geoLockeR/blob/main/R/fia_evals.R)
        and
        [fia_evals()](https://github.com/DHLocke/geoLockeR/blob/main/R/fia_evals.R),
        and
        [ufia_eval_meas_year()](https://github.com/DHLocke/geoLockeR/blob/main/R/fia_evals.R)
        and
        [fia_eval_meas_year()](https://github.com/DHLocke/geoLockeR/blob/main/R/fia_evals.R)
    3.  choosing evaluations for each state or city, with
        [ufia_select_evals()](https://github.com/DHLocke/geoLockeR/blob/main/R/fia_select_evals.R)
        and
        [fia_select_evals()](https://github.com/DHLocke/geoLockeR/blob/main/R/fia_select_evals.R)
    4.  getting the plot data, with
        [ufia_plots()](https://github.com/DHLocke/geoLockeR/blob/main/R/fia_plots.R)
        and
        [fia_plots()](https://github.com/DHLocke/geoLockeR/blob/main/R/fia_plots.R)
    5.  getting the conditions (for area) or the trees
    6.  filtering conditions or trees and summing them to plots
    7.  estimating totals or ratios, with standard errors
    8.  linking plots to Census tracts or other polygons

    [ufia_read()](https://github.com/DHLocke/geoLockeR/blob/main/R/fia_read.R)
    and
    [fia_read()](https://github.com/DHLocke/geoLockeR/blob/main/R/fia_read.R)
    read the tables, and
    [ufia_decode()](https://github.com/DHLocke/geoLockeR/blob/main/R/fia_decode.R)
    and
    [fia_decode()](https://github.com/DHLocke/geoLockeR/blob/main/R/fia_decode.R)
    label the codes.

    This is under active development. Steps v to viii are not available
    yet.

    More information is in the user guides for [Urban
    FIA](https://research.fs.usda.gov/understory/urban-forest-inventory-and-analysis-database-user-guide)
    and
    [FIA](https://research.fs.usda.gov/understory/forest-inventory-and-analysis-database-user-guide-nfi).

4.  **Temperature Conversions:** functions including
    [fahr_to_cel()](https://github.com/DHLocke/geoLockeR/blob/main/R/fahr_to_cel.R),
    [cel_to_fahr()](https://github.com/DHLocke/geoLockeR/blob/main/R/cel_to_fahr.R),
    which convert from degrees Fahrenheit to degrees Celsius, and
    degrees Celsius to degrees Fahrenheit, respectively.

5.  **Regular Expressions (regex) in Action**

    - [phone_it_in](https://github.com/DHLocke/geoLockeR/blob/main/R/phone_it_in.R)
      which standardizes 7 and 10 digit phone numbers with regular
      expressions, pulled from a
      [stackoverflow](https://stackoverflow.com/questions/34616466/formatting-phone-numbers-in-r)
      answer by
      [Benjamin](https://stackoverflow.com/users/1017276/benjamin).

    - [text_in_parens](https://github.com/DHLocke/geoLockeR/blob/main/R/text_in_parens.R)
      which extracts text from within parentheses, which is surprisingly
      difficult! Taken from [this
      post](https://community.rstudio.com/t/extract-text-between-brakets/43448/6).

    - [str_replace_many](https://github.com/DHLocke/geoLockeR/blob/main/R/str_replace_many.R)
      like
      [stringr::str_replace_all](https://stringr.tidyverse.org/reference/str_replace.html)
      but accepts many from and to replacements at once, copied from
      [@JosiahParry](https://gist.github.com/JosiahParry) ’s
      [Gist](https://gist.github.com/JosiahParry/7d953f4af6848e7012566f7abfc63473).

    - [pad_geoid](https://github.com/DHLocke/geoLockeR/blob/main/R/pad_geoid.R)
      which restores the leading zeros that US Census GEOIDs lose when
      they are read as numbers, and flags the ones it can’t repair.

6.  **Potpourri (strange since the package is *already* a bag of
    miscellany):**

    - [set_up_dirs()](https://github.com/DHLocke/geoLockeR/blob/main/R/set_up_dirs.R)
      makes commonly-used folders to expedite project set up, and create
      standardization across projects. It reports the folders that
      already exist and leaves them alone. This makes it easier to
      re-use snippets of code from other projects to save out tables and
      figures.

    - [save_fig()](https://github.com/DHLocke/geoLockeR/blob/main/R/save_fig.R)
      saves a ggplot to a folder, such as the figures folder made by
      set_up_dirs(), with a standard size and today’s date in the file
      name.

    - [select_and_plot_mod()](https://github.com/DHLocke/geoLockeR/blob/main/R/select_and_plot_mod.R)
      picks the best of two or more models, prints its summary, and
      plots its predictions for the terms you choose, or for its first
      two predictors.

    - [logit()](https://github.com/DHLocke/geoLockeR/blob/main/R/logit.R)
      and
      [inv_logit()](https://github.com/DHLocke/geoLockeR/blob/main/R/inv_logit.R)
      which takes logit and the inverse logit of proportions, copied
      from the boot package.

    - [%nin%](https://github.com/DHLocke/geoLockeR/blob/main/R/nin.R)
      which is a ‘not in’ operator, the complement to %in%, and like
      dplyr::anti_join but for vectors instead of data frame columns.
      This is affectionately also known as the [Trent
      Reznor](https://en.wikipedia.org/wiki/Trent_Reznor) function, in
      honor of the front man of the industrial rock band Nine Inch
      Nails, often abbreviated as “NIИ”.

## Renamed functions

These functions have new names. The old names still work, but give a
warning.

| Old name | New name |
|----|----|
| [`get_inla()`](https://dhlocke.github.io/geoLockeR/reference/geoLockeR-deprecated.md) | [`see_inla()`](https://dhlocke.github.io/geoLockeR/reference/see_inla.md) |
| [`get_crs()`](https://dhlocke.github.io/geoLockeR/reference/geoLockeR-deprecated.md) | [`see_crs()`](https://dhlocke.github.io/geoLockeR/reference/see_crs.md) |
| [`to_cel()`](https://dhlocke.github.io/geoLockeR/reference/geoLockeR-deprecated.md) | [`fahr_to_cel()`](https://dhlocke.github.io/geoLockeR/reference/fahr_to_cel.md) |
| [`to_fahr()`](https://dhlocke.github.io/geoLockeR/reference/geoLockeR-deprecated.md) | [`cel_to_fahr()`](https://dhlocke.github.io/geoLockeR/reference/cel_to_fahr.md) |
