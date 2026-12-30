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

Download Urban FIA and FIA data. More functions are under active
development.

- [`fia_get()`](https://dhlocke.github.io/geoLockeR/reference/fia_get.md)
  [`ufia_get()`](https://dhlocke.github.io/geoLockeR/reference/fia_get.md)
  : Download standard and Urban FIA tables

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
