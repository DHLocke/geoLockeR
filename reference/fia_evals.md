# List Urban FIA and FIA evaluations

An evaluation (EVALID) is a group of plots that represents one
population, for one report year and one kind of estimate. A plot belongs
to many evaluations, so estimates must use one at a time or plots are
counted more than once.

`ufia_evals()` and `fia_evals()` list every evaluation.
`ufia_eval_meas_year()` and `fia_eval_meas_year()` give the years the
plots in each one were measured, because a report year summarizes
several earlier years of field work.

## Usage

``` r
ufia_evals(dir = getOption("ufia.dir", "FIADB_URBAN_ENTIRE_CSV"))

ufia_eval_meas_year(
  evalids = NULL,
  dir = getOption("ufia.dir", "FIADB_URBAN_ENTIRE_CSV")
)

fia_evals(states = NULL, dir = getOption("fia.dir", "FIADB_CSV"))

fia_eval_meas_year(evalids, dir = getOption("fia.dir", "FIADB_CSV"))
```

## Arguments

- dir:

  the folder holding the CSVs. By default, `'FIADB_URBAN_ENTIRE_CSV'`
  for
  [`ufia_read()`](https://dhlocke.github.io/geoLockeR/reference/fia_read.md)
  and `'FIADB_CSV'` for
  [`fia_read()`](https://dhlocke.github.io/geoLockeR/reference/fia_read.md),
  both in the working directory. See Details to change it everywhere at
  once.

- evalids:

  the EVALIDs to look up. By default, `ufia_eval_meas_year()` looks up
  all of them.

- states:

  which states to read: abbreviations (`c('MD', 'VA')`), state FIPS
  codes (24), or EVALIDs. By default, every state in the folder, which
  can be large. Ignored for tables that start with REF\_, which are
  national.

## Value

The evals functions return a tibble with one row per evaluation,
including EVALID, EVAL_TYPE, REPORT_YEAR, and POPULATION_NAME, which is
a city or a state's urban areas for Urban FIA, and a state for standard
FIA. In standard FIA an EVALID can have several types, and has one row
for each.

The meas_year functions return a tibble with one row per EVALID, and the
median, first, and last year its plots were measured (MEAS_YEAR_MEDIAN,
MEAS_YEAR_MIN, MEAS_YEAR_MAX) and the number of plots (N_PLOTS).

## Details

The types of evaluation (EVAL_TYPE) are listed in
[`ufia_select_evals()`](https://dhlocke.github.io/geoLockeR/reference/fia_select_evals.md)
and
[`fia_select_evals()`](https://dhlocke.github.io/geoLockeR/reference/fia_select_evals.md).

## FIA user guides

- [Urban Forest Inventory and Analysis Database user
  guide](https://research.fs.usda.gov/understory/urban-forest-inventory-and-analysis-database-user-guide),
  for the Urban FIA tables

- [Forest Inventory and Analysis Database user
  guide](https://research.fs.usda.gov/understory/forest-inventory-and-analysis-database-user-guide-nfi),
  for the standard FIA tables

## References

Urban FIADB user guide v13.0, section 4.10 (POP_STRATUM_CALC). FIADB
user guide v9.4, sections 9.2 (POP_EVAL), 9.5 (POP_EVAL_TYP), and 9.6
(POP_PLOT_STRATUM_ASSGN).

## See also

[`ufia_select_evals()`](https://dhlocke.github.io/geoLockeR/reference/fia_select_evals.md)
and
[`fia_select_evals()`](https://dhlocke.github.io/geoLockeR/reference/fia_select_evals.md)
to choose one evaluation for each population

## Examples

``` r
if (FALSE) { # \dontrun{
# which cities have Urban FIA data?
ufia_evals() |> dplyr::distinct(POPULATION_NAME)
ufia_eval_meas_year()

# FIA in Maryland
fia_evals('MD')
fia_eval_meas_year('242101')
} # }
```
