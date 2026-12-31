# Package index

## Spatial support

Find spatial layers in memory, check and match their CRS, and speed up
sf functions.

- [`see_sf()`](https://dhlocke.github.io/geoLockeR/reference/see_sf.md)
  : get sf objects in memory as character vector
- [`see_spatial()`](https://dhlocke.github.io/geoLockeR/reference/see_spatial.md)
  : get spatial (sf, sp, raster, terra, stars) objects in memory as
  character vector
- [`see_crs()`](https://dhlocke.github.io/geoLockeR/reference/see_crs.md)
  : get the coordinate reference system (CRS) for spatial objects in
  memory
- [`match_crs()`](https://dhlocke.github.io/geoLockeR/reference/match_crs.md)
  : Put several layers in the same coordinate reference system (CRS)
- [`st_parallel()`](https://dhlocke.github.io/geoLockeR/reference/st_parallel.md)
  : run any simple features function in parallel

## INLA support

Find, summarize, graph, and compare models fit with the INLA package.
The examples show code without results, because INLA is not installed
where this site is built.

- [`see_inla()`](https://dhlocke.github.io/geoLockeR/reference/see_inla.md)
  : get names of INLA models in memory as character vector
- [`inla_plot_fe()`](https://dhlocke.github.io/geoLockeR/reference/inla_plot_fe.md)
  : Plot fixed effects from model fit with INLA::inla
- [`inla_table_fe()`](https://dhlocke.github.io/geoLockeR/reference/inla_table_fe.md)
  : Table of fixed effects from model fit with INLA::inla
- [`inla_table_hyper()`](https://dhlocke.github.io/geoLockeR/reference/inla_table_hyper.md)
  : Table of hyperparameters from model fit with INLA::inla
- [`inla_compare()`](https://dhlocke.github.io/geoLockeR/reference/inla_compare.md)
  : Compare models fit with INLA::inla in one ranked table

## Urban FIA and FIA

Download, read, and label Urban FIA and FIA data, choose evaluations,
and get their plots. More functions are under active development.

- [`ufia_decode()`](https://dhlocke.github.io/geoLockeR/reference/fia_decode.md)
  [`fia_decode()`](https://dhlocke.github.io/geoLockeR/reference/fia_decode.md)
  : Add labels to Urban FIA and FIA codes
- [`ufia_evals()`](https://dhlocke.github.io/geoLockeR/reference/fia_evals.md)
  [`ufia_eval_meas_year()`](https://dhlocke.github.io/geoLockeR/reference/fia_evals.md)
  [`fia_evals()`](https://dhlocke.github.io/geoLockeR/reference/fia_evals.md)
  [`fia_eval_meas_year()`](https://dhlocke.github.io/geoLockeR/reference/fia_evals.md)
  : List Urban FIA and FIA evaluations
- [`ufia_get()`](https://dhlocke.github.io/geoLockeR/reference/fia_get.md)
  [`fia_get()`](https://dhlocke.github.io/geoLockeR/reference/fia_get.md)
  : Download Urban FIA and FIA tables
- [`ufia_plots()`](https://dhlocke.github.io/geoLockeR/reference/fia_plots.md)
  [`fia_plots()`](https://dhlocke.github.io/geoLockeR/reference/fia_plots.md)
  : Get the Urban FIA or FIA plots in an evaluation
- [`ufia_read()`](https://dhlocke.github.io/geoLockeR/reference/fia_read.md)
  [`ufia_clear_cache()`](https://dhlocke.github.io/geoLockeR/reference/fia_read.md)
  [`fia_read()`](https://dhlocke.github.io/geoLockeR/reference/fia_read.md)
  [`fia_clear_cache()`](https://dhlocke.github.io/geoLockeR/reference/fia_read.md)
  : Read Urban FIA and FIA tables
- [`ufia_ref_map`](https://dhlocke.github.io/geoLockeR/reference/fia_ref_map.md)
  [`fia_ref_map`](https://dhlocke.github.io/geoLockeR/reference/fia_ref_map.md)
  : Which reference table explains each Urban FIA and FIA code
- [`ufia_select_evals()`](https://dhlocke.github.io/geoLockeR/reference/fia_select_evals.md)
  [`fia_select_evals()`](https://dhlocke.github.io/geoLockeR/reference/fia_select_evals.md)
  [`acs_midyear()`](https://dhlocke.github.io/geoLockeR/reference/fia_select_evals.md)
  : Choose one Urban FIA or FIA evaluation for each population

## Temperature conversions

Convert between degrees Fahrenheit and degrees Celsius.

- [`fahr_to_cel()`](https://dhlocke.github.io/geoLockeR/reference/fahr_to_cel.md)
  : convert Fahrenheit to Celsius
- [`cel_to_fahr()`](https://dhlocke.github.io/geoLockeR/reference/cel_to_fahr.md)
  : convert Celsius to Fahrenheit

## Regular expressions (regex) in action

Clean up phone numbers, Census GEOIDs, and other text.

- [`phone_it_in()`](https://dhlocke.github.io/geoLockeR/reference/phone_it_in.md)
  : clean up US phone numbers
- [`text_in_parens()`](https://dhlocke.github.io/geoLockeR/reference/text_in_parens.md)
  : extract text from within parentheses
- [`str_replace_many()`](https://dhlocke.github.io/geoLockeR/reference/str_replace_many.md)
  : replace many patterns in a string at once
- [`pad_geoid()`](https://dhlocke.github.io/geoLockeR/reference/pad_geoid.md)
  : Restore leading zeros in US Census GEOIDs

## Potpourri

Set up projects, save figures, choose models, and other odds and ends.

- [`set_up_dirs()`](https://dhlocke.github.io/geoLockeR/reference/set_up_dirs.md)
  : set up directories
- [`save_fig()`](https://dhlocke.github.io/geoLockeR/reference/save_fig.md)
  : save a plot as a dated png
- [`select_and_plot_mod()`](https://dhlocke.github.io/geoLockeR/reference/select_and_plot_mod.md)
  : Pick the best of several models, summarize it, and plot its
  predictions
- [`logit()`](https://dhlocke.github.io/geoLockeR/reference/logit.md) :
  logit function
- [`inv_logit()`](https://dhlocke.github.io/geoLockeR/reference/inv_logit.md)
  : inverse logit function
- [`` `%nin%` ``](https://dhlocke.github.io/geoLockeR/reference/grapes-nin-grapes.md)
  : Not in, the opposite of %in%

## Renamed functions

The old names still work, but give a warning.

- [`get_inla()`](https://dhlocke.github.io/geoLockeR/reference/geoLockeR-deprecated.md)
  [`get_crs()`](https://dhlocke.github.io/geoLockeR/reference/geoLockeR-deprecated.md)
  [`to_cel()`](https://dhlocke.github.io/geoLockeR/reference/geoLockeR-deprecated.md)
  [`to_fahr()`](https://dhlocke.github.io/geoLockeR/reference/geoLockeR-deprecated.md)
  : Deprecated functions in geoLockeR
