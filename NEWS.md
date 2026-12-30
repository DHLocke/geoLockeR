# geoLockeR 0.2.0 (2026-12-31)

## Urban FIA and FIA

* `ufia_select_evals()` and `fia_select_evals()` choose one evaluation for each population: the latest, or the one closest to a year you choose.
* `ufia_plots()` and `fia_plots()` get the plots in those evaluations, with the stratum, acres, and adjustment factors needed for estimates.
* `acs_midyear()` gives the middle year of an American Community Survey 5-year release, for matching an evaluation to Census data.

# geoLockeR 0.1.0 (2026-12-30)

First numbered version.

## Urban FIA and FIA

* `ufia_get()` and `fia_get()` download the Urban FIA and FIA tables.
* `ufia_read()` and `fia_read()` read a table by name and keep it in memory. `ufia_clear_cache()` and `fia_clear_cache()` free that memory.
* `ufia_decode()` and `fia_decode()` add labels to code columns, using `ufia_ref_map` and `fia_ref_map`.
* `ufia_evals()` and `fia_evals()` list the evaluations. `ufia_eval_meas_year()` and `fia_eval_meas_year()` give the years their plots were measured.

## Other new functions

* `match_crs()` puts several layers in the same CRS.
* `pad_geoid()` restores the leading zeros that Census GEOIDs lose when they are read as numbers.
* `save_fig()` saves a ggplot with a standard size and today's date in the file name.
* `inla_compare()` ranks INLA models, and `inla_table_hyper()` makes a table of their hyperparameters.
* `st_parallel()`, `set_up_dirs()`, `str_replace_many()`, and `select_and_plot_mod()` are now available to use. They were in the code before, but not exported.

## Renamed functions

The old names still work, but give a warning.

* `get_crs()` is now `see_crs()`, and it reports every kind of spatial layer by default, not only sf.
* `get_inla()` is now `see_inla()`.
* `to_cel()` is now `fahr_to_cel()`, and `to_fahr()` is now `cel_to_fahr()`.
