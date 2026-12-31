# Changelog

## geoLockeR 0.2.0 (2026-12-31)

### Urban FIA and FIA

- [`ufia_select_evals()`](https://dhlocke.github.io/geoLockeR/reference/fia_select_evals.md)
  and
  [`fia_select_evals()`](https://dhlocke.github.io/geoLockeR/reference/fia_select_evals.md)
  choose one evaluation for each population: the latest, or the one
  closest to a year you choose.
- [`ufia_plots()`](https://dhlocke.github.io/geoLockeR/reference/fia_plots.md)
  and
  [`fia_plots()`](https://dhlocke.github.io/geoLockeR/reference/fia_plots.md)
  get the plots in those evaluations, with the stratum, acres, and
  adjustment factors needed for estimates.
- [`acs_midyear()`](https://dhlocke.github.io/geoLockeR/reference/fia_select_evals.md)
  gives the middle year of an American Community Survey 5-year release,
  for matching an evaluation to Census data.

## geoLockeR 0.1.0 (2026-12-30)

First numbered version.

### Urban FIA and FIA

- [`ufia_get()`](https://dhlocke.github.io/geoLockeR/reference/fia_get.md)
  and
  [`fia_get()`](https://dhlocke.github.io/geoLockeR/reference/fia_get.md)
  download the Urban FIA and FIA tables.
- [`ufia_read()`](https://dhlocke.github.io/geoLockeR/reference/fia_read.md)
  and
  [`fia_read()`](https://dhlocke.github.io/geoLockeR/reference/fia_read.md)
  read a table by name and keep it in memory.
  [`ufia_clear_cache()`](https://dhlocke.github.io/geoLockeR/reference/fia_read.md)
  and
  [`fia_clear_cache()`](https://dhlocke.github.io/geoLockeR/reference/fia_read.md)
  free that memory.
- [`ufia_decode()`](https://dhlocke.github.io/geoLockeR/reference/fia_decode.md)
  and
  [`fia_decode()`](https://dhlocke.github.io/geoLockeR/reference/fia_decode.md)
  add labels to code columns, using `ufia_ref_map` and `fia_ref_map`.
- [`ufia_evals()`](https://dhlocke.github.io/geoLockeR/reference/fia_evals.md)
  and
  [`fia_evals()`](https://dhlocke.github.io/geoLockeR/reference/fia_evals.md)
  list the evaluations.
  [`ufia_eval_meas_year()`](https://dhlocke.github.io/geoLockeR/reference/fia_evals.md)
  and
  [`fia_eval_meas_year()`](https://dhlocke.github.io/geoLockeR/reference/fia_evals.md)
  give the years their plots were measured.

### Other new functions

- [`match_crs()`](https://dhlocke.github.io/geoLockeR/reference/match_crs.md)
  puts several layers in the same CRS.
- [`pad_geoid()`](https://dhlocke.github.io/geoLockeR/reference/pad_geoid.md)
  restores the leading zeros that Census GEOIDs lose when they are read
  as numbers.
- [`save_fig()`](https://dhlocke.github.io/geoLockeR/reference/save_fig.md)
  saves a ggplot with a standard size and today’s date in the file name.
- [`inla_compare()`](https://dhlocke.github.io/geoLockeR/reference/inla_compare.md)
  ranks INLA models, and
  [`inla_table_hyper()`](https://dhlocke.github.io/geoLockeR/reference/inla_table_hyper.md)
  makes a table of their hyperparameters.
- [`st_parallel()`](https://dhlocke.github.io/geoLockeR/reference/st_parallel.md),
  [`set_up_dirs()`](https://dhlocke.github.io/geoLockeR/reference/set_up_dirs.md),
  [`str_replace_many()`](https://dhlocke.github.io/geoLockeR/reference/str_replace_many.md),
  and
  [`select_and_plot_mod()`](https://dhlocke.github.io/geoLockeR/reference/select_and_plot_mod.md)
  are now available to use. They were in the code before, but not
  exported.

### Renamed functions

The old names still work, but give a warning.

- [`get_crs()`](https://dhlocke.github.io/geoLockeR/reference/geoLockeR-deprecated.md)
  is now
  [`see_crs()`](https://dhlocke.github.io/geoLockeR/reference/see_crs.md),
  and it reports every kind of spatial layer by default, not only sf.
- [`get_inla()`](https://dhlocke.github.io/geoLockeR/reference/geoLockeR-deprecated.md)
  is now
  [`see_inla()`](https://dhlocke.github.io/geoLockeR/reference/see_inla.md).
- [`to_cel()`](https://dhlocke.github.io/geoLockeR/reference/geoLockeR-deprecated.md)
  is now
  [`fahr_to_cel()`](https://dhlocke.github.io/geoLockeR/reference/fahr_to_cel.md),
  and
  [`to_fahr()`](https://dhlocke.github.io/geoLockeR/reference/geoLockeR-deprecated.md)
  is now
  [`cel_to_fahr()`](https://dhlocke.github.io/geoLockeR/reference/cel_to_fahr.md).
