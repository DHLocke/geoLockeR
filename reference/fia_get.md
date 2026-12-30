# Download Urban FIA and FIA tables

`ufia_get()` downloads the Urban Forest Inventory and Analysis (Urban
FIA) tables and `fia_get()` downloads the standard Forest Inventory and
Analysis (FIA) tables.

`ufia_get()` gets every Urban FIA table, for every city and state, from
one national zip file on the [Urban
DataMart](https://research.fs.usda.gov/products/dataandtools/urban-datamart).

`fia_get()` gets tables from the US Forest Service's [FIA
DataMart](https://research.fs.usda.gov/products/dataandtools/fia-datamart)
as zip files, unzips them into one folder of CSVs, and logs what
happened. By default it gets them for the 27 states that also have Urban
FIA plots. It is safe to run again: files that are already there are
skipped, so an interrupted download picks up where it stopped.

## Usage

``` r
ufia_get(
  dir = getOption("ufia.dir", "FIADB_URBAN_ENTIRE_CSV"),
  overwrite = FALSE,
  keep_zips = FALSE,
  tries = 3,
  url = "https://apps.fs.usda.gov/fia/datamart/urban/FIADB_URBAN_ENTIRE_CSV.zip"
)

fia_get(
  states = c("CA", "CT", "DE", "IL", "IN", "IA", "KS", "ME", "MD", "MA", "MI", "MN",
    "MO", "NE", "NJ", "NY", "ND", "OH", "OR", "PA", "RI", "TX", "VT", "VA", "WA", "WV",
    "WI"),
  tables = "core",
  dir = getOption("fia.dir", "FIADB_CSV"),
  reference = TRUE,
  keep_zips = FALSE,
  tries = 3,
  base_url = "https://apps.fs.usda.gov/fia/datamart/CSV"
)
```

## Arguments

- dir:

  the folder to save the CSVs into. It is made if it does not exist. By
  default, `'FIADB_URBAN_ENTIRE_CSV'` for `ufia_get()` and `'FIADB_CSV'`
  for `fia_get()`, both in the working directory. These are the folders
  [`ufia_read()`](https://dhlocke.github.io/geoLockeR/reference/fia_read.md)
  and
  [`fia_read()`](https://dhlocke.github.io/geoLockeR/reference/fia_read.md)
  look in.

- overwrite:

  if TRUE, `ufia_get()` downloads the tables again and replaces the ones
  in `dir`. Use this when FIA releases new data. FALSE by default, which
  does nothing when the tables are already there.

- keep_zips:

  if TRUE, keeps the zip files in a folder called `_zips` inside `dir`.
  FALSE by default.

- tries:

  number of times to try each file before giving up, 3 by default

- url:

  web address of the zip file with every Urban FIA table as a CSV. Only
  needed if the DataMart moves.

- states:

  two-letter state abbreviations. By default the 27 states with Urban
  FIA plots. DC is not available, see Details.

- tables:

  which tables to download: `'core'` (the default) for the 16 listed in
  Details, `'all'` for every table, or the names of the ones you want,
  such as `c('PLOT', 'TREE')`. `'core'` can be combined with other
  names.

- reference:

  if TRUE, the default, also downloads the national reference tables,
  such as REF_SPECIES and REF_FOREST_TYPE

- base_url:

  web address of the folder holding the zip files. Only needed if the
  DataMart moves.

## Value

a tibble with one row per zip file, returned invisibly. `ufia_get()` has
one zip file, so one row. The columns are `name`, such as "RI_PLOT", and
`status`, which is "ok", "skipped", or "failed: " followed by the
reason. Files that fail also give a warning.

## Details

For `fia_get()`, the core tables are:

- plots and trees: PLOT, COND, SUBPLOT, SUBP_COND, TREE, SEEDLING,
  SITETREE

- population estimation: POP_EVAL, POP_EVAL_GRP, POP_EVAL_TYP,
  POP_ESTN_UNIT, POP_STRATUM, POP_PLOT_STRATUM_ASSGN

- sample organization and geography: SURVEY, COUNTY, PLOTGEOM

The standard FIA files are large. Every table for all 27 states is many
GB, and the tree tables for states such as TX, MN, WI and MO are the
largest. Try one small state first, like Rhode Island (abbreviated
"RI").

DC has Urban FIA plots, but the DataMart has no standard FIA files for
it.

`fia_get()` saves its log in `dir` as `_download_log.csv` and updates it
after each file. To download newer versions of files you already have,
delete them or use a new folder.

## FIA user guides

- [Urban Forest Inventory and Analysis Database user
  guide](https://research.fs.usda.gov/understory/urban-forest-inventory-and-analysis-database-user-guide),
  for the Urban FIA tables

- [Forest Inventory and Analysis Database user
  guide](https://research.fs.usda.gov/understory/forest-inventory-and-analysis-database-user-guide-nfi),
  for the standard FIA tables

## See also

[`ufia_read()`](https://dhlocke.github.io/geoLockeR/reference/fia_read.md)
and
[`fia_read()`](https://dhlocke.github.io/geoLockeR/reference/fia_read.md)
to read the tables

## Examples

``` r
if (FALSE) { # \dontrun{
# every Urban FIA table
ufia_get()
ufia_read('ID_PLOT')

# FIA, starting small: two tables for Rhode Island
fia_get('RI', tables = c('PLOT', 'COND'))
plots <- read.csv('FIADB_CSV/RI_PLOT.csv')

# the core tables for Maryland and Pennsylvania
fia_get(c('MD', 'PA'))

# the core tables for all 27 states with Urban FIA plots
log <- fia_get()

# did anything fail? Run it again to retry only those
log[startsWith(log$status, 'failed'), ]
} # }
```
