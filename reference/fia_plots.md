# Get the Urban FIA or FIA plots in an evaluation

Makes the plot frame: every plot in the evaluations you choose, with the
stratum, acres, and adjustment factors needed for estimates.

`ufia_plots()` is for Urban FIA and `fia_plots()` is for standard FIA.
Both use the same names for the estimation columns, so what follows
works on either.

## Usage

``` r
ufia_plots(
  evals = NULL,
  decode = TRUE,
  verbose = getOption("ufia.verbose", TRUE),
  dir = getOption("ufia.dir", "FIADB_URBAN_ENTIRE_CSV")
)

fia_plots(
  evals,
  decode = TRUE,
  verbose = getOption("ufia.verbose", TRUE),
  dir = getOption("fia.dir", "FIADB_CSV")
)
```

## Arguments

- evals:

  the output of
  [`ufia_select_evals()`](https://dhlocke.github.io/geoLockeR/reference/fia_select_evals.md)
  or
  [`fia_select_evals()`](https://dhlocke.github.io/geoLockeR/reference/fia_select_evals.md),
  or a character vector of EVALIDs. For `ufia_plots()`, NULL (the
  default) returns every plot without the estimation columns.

- decode:

  if TRUE, the default, adds labels with
  [`ufia_decode()`](https://dhlocke.github.io/geoLockeR/reference/fia_decode.md)
  or
  [`fia_decode()`](https://dhlocke.github.io/geoLockeR/reference/fia_decode.md)

- verbose:

  if TRUE, and the tidylog package is installed, reports how many rows
  each join and filter matched. Turn this off everywhere with
  `options(ufia.verbose = FALSE)`.

- dir:

  the folder holding the CSVs. By default, `'FIADB_URBAN_ENTIRE_CSV'`
  for
  [`ufia_read()`](https://dhlocke.github.io/geoLockeR/reference/fia_read.md)
  and `'FIADB_CSV'` for
  [`fia_read()`](https://dhlocke.github.io/geoLockeR/reference/fia_read.md),
  both in the working directory. See Details to change it everywhere at
  once.

## Value

a tibble with one row per plot for each evaluation. The columns include:

- SOURCE: "standard" or "urban", to tell the two apart when they are
  combined

- PLT_CN: the plot, for a single visit

- EVALID, EVAL_NAME, REPORT_YEAR, POPULATION_NAME: the evaluation

- ESTN_UNIT_NAME, ESTN_UNIT_ACRES: the estimation unit

- STRATUM_NAME, STRATUM_WEIGHT, STRATUM_ACRES, EXPNS (acres per plot):
  the stratum

- STRATUM_SUBPLOT_ADJ_FACTOR, STRATUM_MICROPLOT_ADJ_FACTOR, and for
  standard FIA, STRATUM_MACROPLOT_ADJ_FACTOR: the adjustments for the
  parts of plots that could not be sampled

- every column of ID_PLOT for Urban FIA, or PLOT for standard FIA

## Details

The coordinates (LAT and LON) are the public ones, which are moved by up
to about a mile, and some are swapped with a similar plot in the same
county.

Some urban inventories reuse standard FIA plots that fall inside the
city. Check for overlap before adding urban and standard totals for the
same place. Use SOURCE together with PLT_CN to identify plots in
combined data, because the two databases are numbered separately.

## FIA user guides

- [Urban Forest Inventory and Analysis Database user
  guide](https://research.fs.usda.gov/understory/urban-forest-inventory-and-analysis-database-user-guide),
  for the Urban FIA tables

- [Forest Inventory and Analysis Database user
  guide](https://research.fs.usda.gov/understory/forest-inventory-and-analysis-database-user-guide-nfi),
  for the standard FIA tables

## References

Urban FIADB user guide v13.0, sections 3.6 (ID_PLOT), 3.9
(ID_PLOT_STRAT_CALC_ASSGN), and 4.10 (POP_STRATUM_CALC). FIADB user
guide v9.4, sections 2.4 (PLOT), 9.1 (POP_ESTN_UNIT), 9.6
(POP_PLOT_STRATUM_ASSGN), and 9.7 (POP_STRATUM).

## See also

[`ufia_select_evals()`](https://dhlocke.github.io/geoLockeR/reference/fia_select_evals.md)
and
[`fia_select_evals()`](https://dhlocke.github.io/geoLockeR/reference/fia_select_evals.md)
to choose the evaluations

## Examples

``` r
if (FALSE) { # \dontrun{
# Urban FIA plots in Baltimore
ufia_select_evals('Curr', populations = 'Baltimore, Maryland Urban Area') |>
  ufia_plots()

# standard FIA plots in Maryland
fia_select_evals('EXPVOL', states = 'MD') |> fia_plots()
} # }
```
