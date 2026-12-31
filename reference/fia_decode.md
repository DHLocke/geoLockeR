# Add labels to Urban FIA and FIA codes

Adds a readable label next to each code column. `ufia_decode()` is for
the Urban FIA tables and `fia_decode()` is for the standard FIA tables.

Most codes get one new column, such as OWNGRPCD_LABEL. The species code
SPCD gets three: SPCD_COMMON_NAME, SPCD_SCIENTIFIC_NAME, and SPCD_GENUS.
Tables with STATECD, UNITCD, and COUNTYCD also get the county name,
COUNTYNM.

## Usage

``` r
ufia_decode(
  df,
  ref_map = ufia_ref_map,
  overrides = NULL,
  dir = getOption("ufia.dir", "FIADB_URBAN_ENTIRE_CSV")
)

fia_decode(
  df,
  ref_map = fia_ref_map,
  overrides = NULL,
  dir = getOption("fia.dir", "FIADB_CSV")
)
```

## Arguments

- df:

  a table with FIA code columns

- ref_map:

  which reference table explains each code, a table like
  [ufia_ref_map](https://dhlocke.github.io/geoLockeR/reference/fia_ref_map.md)
  or
  [fia_ref_map](https://dhlocke.github.io/geoLockeR/reference/fia_ref_map.md)

- overrides:

  rows in the same layout as `ref_map` that take priority over it, see
  the examples

- dir:

  the folder holding the CSVs. By default, `'FIADB_URBAN_ENTIRE_CSV'`
  for
  [`ufia_read()`](https://dhlocke.github.io/geoLockeR/reference/fia_read.md)
  and `'FIADB_CSV'` for
  [`fia_read()`](https://dhlocke.github.io/geoLockeR/reference/fia_read.md),
  both in the working directory. See Details to change it everywhere at
  once.

## Value

`df` with label columns added. No rows are added or removed. Codes that
are not in the reference table get an NA label. Columns that already
have labels are left alone.

## Details

Codes are compared as numbers, because some tables store them as 22500.0
and the reference tables as 22500.

[`ufia_plots()`](https://dhlocke.github.io/geoLockeR/reference/fia_plots.md)
and
[`fia_plots()`](https://dhlocke.github.io/geoLockeR/reference/fia_plots.md)
do this for you, unless `decode = FALSE`.

## FIA user guides

- [Urban Forest Inventory and Analysis Database user
  guide](https://research.fs.usda.gov/understory/urban-forest-inventory-and-analysis-database-user-guide),
  for the Urban FIA tables

- [Forest Inventory and Analysis Database user
  guide](https://research.fs.usda.gov/understory/forest-inventory-and-analysis-database-user-guide-nfi),
  for the standard FIA tables

## References

Urban FIADB user guide v13.0, chapter 5 (reference tables). FIADB user
guide v9.4, section 2.3 (COUNTY) and chapter 11 (reference tables).

## See also

[ufia_ref_map](https://dhlocke.github.io/geoLockeR/reference/fia_ref_map.md)
and
[fia_ref_map](https://dhlocke.github.io/geoLockeR/reference/fia_ref_map.md)
for the codes that are labeled

## Examples

``` r
if (FALSE) { # \dontrun{
# Urban FIA
ufia_read('ID_MOTHER_TREE') |> ufia_decode()

# seedlings have their own reference table for IS_PLANTED
ufia_read('ID_SEEDLING') |>
  ufia_decode(
    overrides = data.frame(
        code_col  = 'IS_PLANTED'
      , ref_table = 'REF_SEEDLING_PLANTED'
      , ref_key   = 'VALUE'
    )
  )

# FIA
fia_read('COND', 'MD') |> fia_decode()
} # }
```
