# Choose one Urban FIA or FIA evaluation for each population

Picks the latest evaluation for each population, or the one closest to a
year you choose, such as a Census year. `ufia_select_evals()` is for
Urban FIA, where a population is a city or a state's urban areas.
`fia_select_evals()` is for standard FIA, where it is usually a state.

`acs_midyear()` gives the middle year of an American Community Survey
(ACS) 5-year release, which is a reasonable year to match.

## Usage

``` r
ufia_select_evals(
  type = c("Curr", "FS", "All", "Invs"),
  populations = NULL,
  which = c("latest", "closest"),
  target_year = NULL,
  match_on = c("report_year", "meas_year"),
  dir = getOption("ufia.dir", "FIADB_URBAN_ENTIRE_CSV")
)

fia_select_evals(
  type = "EXPVOL",
  populations = NULL,
  states = NULL,
  which = c("latest", "closest"),
  target_year = NULL,
  match_on = c("report_year", "meas_year"),
  dir = getOption("fia.dir", "FIADB_CSV")
)

acs_midyear(end_year)
```

## Arguments

- type:

  the type of evaluation, see Details

- populations:

  the populations to keep, such as `'Baltimore, Maryland Urban Area'`.
  By default, all of them. The names are in the POPULATION_NAME column
  of
  [`ufia_evals()`](https://dhlocke.github.io/geoLockeR/reference/fia_evals.md)
  and
  [`fia_evals()`](https://dhlocke.github.io/geoLockeR/reference/fia_evals.md).

- which:

  `'latest'` for the most recent report year, or `'closest'` for the one
  nearest to `target_year`. When two are equally close, the later one is
  used.

- target_year:

  the year to match when `which = 'closest'`

- match_on:

  what to compare with `target_year`: `'report_year'`, or `'meas_year'`
  for the median year the plots were measured, which is often closer to
  when the data describe

- dir:

  the folder holding the CSVs. By default, `'FIADB_URBAN_ENTIRE_CSV'`
  for
  [`ufia_read()`](https://dhlocke.github.io/geoLockeR/reference/fia_read.md)
  and `'FIADB_CSV'` for
  [`fia_read()`](https://dhlocke.github.io/geoLockeR/reference/fia_read.md),
  both in the working directory. See Details to change it everywhere at
  once.

- states:

  the states to keep, as abbreviations (`c('MD', 'VA')`) or FIPS codes
  (24). By default, every state in the folder, which is slow when there
  are many.

- end_year:

  the last year of an ACS 5-year release, such as 2023 for 2019-2023

## Value

a tibble with one row per population: its evaluation, report year, and
the years its plots were measured. Give it to
[`ufia_plots()`](https://dhlocke.github.io/geoLockeR/reference/fia_plots.md)
or
[`fia_plots()`](https://dhlocke.github.io/geoLockeR/reference/fia_plots.md).
`acs_midyear()` returns a year.

## Details

The types for Urban FIA are:

- `'Curr'`: trees and area

- `'FS'`: trees and area, using only plots that were fully sampled

- `'All'`: total area and the sample response rate

- `'Invs'`: invasive species

The types for standard FIA include:

- `'EXPVOL'`: number of trees, volume, biomass, and carbon

- `'EXPCURR'`: area

- `'EXPALL'`: all plots, including those not sampled

- `'EXPGROW'`, `'EXPMORT'`, `'EXPREMV'`: growth, mortality, and removals

Texas has two standard FIA populations, "Texas" and "Texas(East)", which
overlap. Keep one of them.

## FIA user guides

- [Urban Forest Inventory and Analysis Database user
  guide](https://research.fs.usda.gov/understory/urban-forest-inventory-and-analysis-database-user-guide),
  for the Urban FIA tables

- [Forest Inventory and Analysis Database user
  guide](https://research.fs.usda.gov/understory/forest-inventory-and-analysis-database-user-guide-nfi),
  for the standard FIA tables

## References

Urban FIADB user guide v13.0, sections 4.10.1 (EVALID) and 4.10.3
(REPORT_YEAR). FIADB user guide v9.4, sections 9.2 (POP_EVAL), 9.5
(POP_EVAL_TYP), and 11.2 (REF_POP_EVAL_TYP_DESCR).

## See also

[`ufia_evals()`](https://dhlocke.github.io/geoLockeR/reference/fia_evals.md)
and
[`fia_evals()`](https://dhlocke.github.io/geoLockeR/reference/fia_evals.md)
to list every evaluation, and
[`ufia_plots()`](https://dhlocke.github.io/geoLockeR/reference/fia_plots.md)
and
[`fia_plots()`](https://dhlocke.github.io/geoLockeR/reference/fia_plots.md)
for the next step

## Examples

``` r
# the middle of the 2019-2023 ACS
acs_midyear(2023)
#> [1] 2021

if (FALSE) { # \dontrun{
# Baltimore, for the evaluation closest to the 2019-2023 ACS
ufia_select_evals(
    'Curr'
  , populations = 'Baltimore, Maryland Urban Area'
  , which = 'closest'
  , target_year = acs_midyear(2023)
)

# the latest evaluation for trees in Maryland
fia_select_evals('EXPVOL', states = 'MD')
} # }
```
