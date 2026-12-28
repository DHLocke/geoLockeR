# set up directories

This creates commonly-used directories quickly, instead of manually
making each folder, one at a time. It first checks which folders already
exist and tells you about them. Those are left alone, along with
everything in them, and only the missing folders are made.

## Usage

``` r
set_up_dirs(
  proj_root,
  folders = c("figures", "scripts", "input_data", "output_tables", "zipped_inputs",
    "saved_sessions")
)
```

## Arguments

- proj_root:

  the project's root folder, this is where the new folders will be
  created. It must already exist.

- folders:

  a vector of strings containing the names of the folders to make. By
  default figures, scripts, input_data, output_tables, zipped_inputs,
  and saved_sessions.

## Value

nothing, called to create folders. Messages report which folders already
existed and which were created.

## See also

[`save_fig()`](https://dhlocke.github.io/geoLockeR/reference/save_fig.md)
for saving graphs to the figures folder

## Examples

``` r
# a temporary folder for this example, use your project's folder instead
proj_root <- file.path(tempdir(), 'my_project')
dir.create(proj_root)

# make the default folders
set_up_dirs(proj_root)
#> ✔ Created: figures, scripts, input_data, output_tables, zipped_inputs, and
#>   saved_sessions
list.files(proj_root)
#> [1] "figures"        "input_data"     "output_tables"  "saved_sessions"
#> [5] "scripts"        "zipped_inputs" 

# safe to run again, existing folders are reported and left alone
set_up_dirs(proj_root)
#> ℹ Already exist, left alone: figures, scripts, input_data, output_tables,
#>   zipped_inputs, and saved_sessions

# or choose your own, here figures already exists and maps is new
set_up_dirs(proj_root, folders = c('figures', 'maps'))
#> ℹ Already exists, left alone: figures
#> ✔ Created: maps
```
