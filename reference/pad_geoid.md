# Restore leading zeros in US Census GEOIDs

GEOIDs for states like Alabama (01) and California (06) lose their
leading zero when they are read as numbers, for example by a
spreadsheet, and then fail to join to other data. This puts the zeros
back and returns text. GEOIDs that cannot be repaired are assigned NA by
default, with a warning, but can be assigned a chosen value with the
"invalid" argument.

## Usage

``` r
pad_geoid(geoid, level, invalid = NA)
```

## Arguments

- geoid:

  vector of GEOIDs, as numbers or text

- level:

  the geography, which sets the length: "state" (2 digits), "county"
  (5), "tract" (11), "block group" (12), "block" (15), "place" (7), or
  "zcta" (5)

- invalid:

  value given to GEOIDs that have the wrong length or contain anything
  other than digits

## Value

a character vector the same length as geoid. Missing values stay
missing.

## Details

Only the zeros a GEOID can really lose are replaced, so a GEOID that is
too short for another reason is flagged instead of padded into a wrong
one. That is one zero, except for ZIP Code Tabulation Areas, which can
start with two (00601, in Puerto Rico).

This checks the format only, not whether the place exists.

## Examples

``` r
pad_geoid(6037, level = 'county')           # Los Angeles County, "06037"
#> [1] "06037"
pad_geoid(c(1, 6, 24), level = 'state')     # "01" "06" "24"
#> [1] "01" "06" "24"
pad_geoid('6037206031', level = 'tract')    # "06037206031"
#> [1] "06037206031"
pad_geoid(c(601, 21201), level = 'zcta')    # "00601" "21201"
#> [1] "00601" "21201"

# too short to be a county, so flagged with a warning
pad_geoid(c(6037, 37), level = 'county')
#> Warning: 1 value cannot be a county GEOID, which has 5 digits.
#> [1] "06037" NA     
pad_geoid(c(6037, 37), level = 'county', invalid = 'Not a county')
#> Warning: 1 value cannot be a county GEOID, which has 5 digits.
#> [1] "06037"        "Not a county"
```
