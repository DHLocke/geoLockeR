# Read Urban FIA and FIA tables

Read a table by name from a folder of FIA CSVs, and keep it in memory so
later calls are instant. `ufia_read()` is for the Urban FIA tables,
which
[`ufia_get()`](https://dhlocke.github.io/geoLockeR/reference/fia_get.md)
downloads. `fia_read()` is for the standard FIA tables, such as the ones
[`fia_get()`](https://dhlocke.github.io/geoLockeR/reference/fia_get.md)
downloads.

Sequence numbers (CN and every column ending in \_CN) and EVALID are
read as character, because they are identifiers with up to 16 digits.
Other column types are guessed from the whole file, so sparse columns
are not mistaken for logical.

## Usage

``` r
ufia_read(
  table,
  cols = NULL,
  dir = getOption("ufia.dir", "FIADB_URBAN_ENTIRE_CSV"),
  refresh = FALSE
)

ufia_clear_cache()

fia_read(
  table,
  states = NULL,
  cols = NULL,
  dir = getOption("fia.dir", "FIADB_CSV"),
  refresh = FALSE
)

fia_clear_cache()
```

## Arguments

- table:

  the name of a table without '.csv', such as `'ID_TREE'` or
  `'REF_SPECIES'`. For `fia_read()`, leave off the state too: `'TREE'`,
  not `'MD_TREE'`.

- cols:

  names of the columns to read. By default, all of them. Names that are
  not in the file are ignored. TREE has about 200 columns, so reading
  only a few saves a lot of memory.

- dir:

  the folder holding the CSVs. By default, `'FIADB_URBAN_ENTIRE_CSV'`
  for `ufia_read()` and `'FIADB_CSV'` for `fia_read()`, both in the
  working directory. See Details to change it everywhere at once.

- refresh:

  if TRUE, reads the file again even if it is in memory. Use this after
  replacing the CSVs with a newer download.

- states:

  which states to read: abbreviations (`c('MD', 'VA')`), state FIPS
  codes (24), or EVALIDs. By default, every state in the folder, which
  can be large. Ignored for tables that start with REF\_, which are
  national.

## Value

a tibble. `fia_read()` stacks the states into one table; a column that
was read as different types in different states becomes character. The
clear_cache functions return nothing.

## Details

Every function that reads FIA tables has a `dir` argument. To set it
once for all of them, use options, for example at the top of a script or
in .Rprofile:

    options(
        ufia.dir = '~/FIA/FIADB_URBAN_ENTIRE_CSV'
      , fia.dir  = '~/FIA/FIADB_CSV'
    )

`ufia_clear_cache()` and `fia_clear_cache()` free the memory used by the
tables. This is useful between states, when looping over many of them.

## FIA user guides

- [Urban Forest Inventory and Analysis Database user
  guide](https://research.fs.usda.gov/understory/urban-forest-inventory-and-analysis-database-user-guide),
  for the Urban FIA tables

- [Forest Inventory and Analysis Database user
  guide](https://research.fs.usda.gov/understory/forest-inventory-and-analysis-database-user-guide-nfi),
  for the standard FIA tables

## References

Urban FIADB user guide v13.0, section 1.3 (keys) and chapters 2 to 5
(tables). FIADB user guide v9.4, chapter 1.

## See also

[`ufia_get()`](https://dhlocke.github.io/geoLockeR/reference/fia_get.md)
and
[`fia_get()`](https://dhlocke.github.io/geoLockeR/reference/fia_get.md)
to download the tables, and
[`ufia_decode()`](https://dhlocke.github.io/geoLockeR/reference/fia_decode.md)
and
[`fia_decode()`](https://dhlocke.github.io/geoLockeR/reference/fia_decode.md)
to add labels

## Examples

``` r
if (FALSE) { # \dontrun{
# Urban FIA
ufia_read('ID_PLOT')

# standard FIA
fia_read('PLOT', 'MD')
fia_read('TREE', c('MD', 'DE'), cols = c('CN', 'PLT_CN', 'SPCD', 'DIA'))

# free the memory
ufia_clear_cache()
fia_clear_cache()
} # }
```
