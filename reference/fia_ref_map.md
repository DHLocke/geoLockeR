# Which reference table explains each Urban FIA and FIA code

The code columns that
[`ufia_decode()`](https://dhlocke.github.io/geoLockeR/reference/fia_decode.md)
and
[`fia_decode()`](https://dhlocke.github.io/geoLockeR/reference/fia_decode.md)
add labels to, and where the labels come from. Give either function your
own version to label other columns.

## Usage

``` r
ufia_ref_map

fia_ref_map
```

## Format

An object of class `tbl_df` (inherits from `tbl`, `data.frame`) with 59
rows and 3 columns.

a tibble with one row per code column:

- code_col: the column with the codes, such as SPCD

- ref_table: the reference table that explains them, such as REF_SPECIES

- ref_key: the column of the reference table that has the codes

## Details

Some urban codes are in the user guide, but their reference tables are
not in the CSVs, so they are not labeled: DMG\_\* (REF_ABSENT_PRESENT),
LAND_COVER_CLASS_CD (REF_LAND_COVER_CLASS), and UTILCLCD
(REF_UTILIZATION_CLASS).

## FIA user guides

- [Urban Forest Inventory and Analysis Database user
  guide](https://research.fs.usda.gov/understory/urban-forest-inventory-and-analysis-database-user-guide),
  for the Urban FIA tables

- [Forest Inventory and Analysis Database user
  guide](https://research.fs.usda.gov/understory/forest-inventory-and-analysis-database-user-guide-nfi),
  for the standard FIA tables

## References

Urban FIADB user guide v13.0, chapter 5. FIADB user guide v9.4, sections
2.5.15 (FORTYPCD), 3.1.16 (SPCD), and 11.3 (REF_FOREST_TYPE).

## See also

[`ufia_decode()`](https://dhlocke.github.io/geoLockeR/reference/fia_decode.md)
and
[`fia_decode()`](https://dhlocke.github.io/geoLockeR/reference/fia_decode.md)

## Examples

``` r
ufia_ref_map
#> # A tibble: 59 × 3
#>    code_col                ref_table                      ref_key
#>    <chr>                   <chr>                          <chr>  
#>  1 PLOT_STATUS_CD          REF_PLOT_STATUS                VALUE  
#>  2 PLOT_NONSAMPLE_REASN_CD REF_PLOT_NONSAMPLE_REASON      VALUE  
#>  3 KINDCD                  REF_SAMPLE_KIND                VALUE  
#>  4 SAMPLE_METHOD_CD        REF_SAMPLE_METHOD_CD           VALUE  
#>  5 ROAD_DIST_CD            REF_HORIZ_DIST_IMPRVD_ROAD     VALUE  
#>  6 WATER_CD                REF_WATER_ON_PLOT              VALUE  
#>  7 SUBP_STATUS_CD          REF_SUBPLOT_STATUS             VALUE  
#>  8 SUBP_NONSAMPLE_REASN_CD REF_SUBPLOT_NONSAMPLE_REASON   VALUE  
#>  9 COND_STATUS_CD          REF_CONDITION_SAMPLING_STATUS  VALUE  
#> 10 COND_NONSAMPLE_REASN_CD REF_CONDITION_NONSAMPLE_REASON VALUE  
#> # ℹ 49 more rows
fia_ref_map
#> # A tibble: 4 × 3
#>   code_col ref_table         ref_key
#>   <chr>    <chr>             <chr>  
#> 1 SPCD     REF_SPECIES       SPCD   
#> 2 SPGRPCD  REF_SPECIES_GROUP SPGRPCD
#> 3 FORTYPCD REF_FOREST_TYPE   VALUE  
#> 4 FLDTYPCD REF_FOREST_TYPE   VALUE  
```
