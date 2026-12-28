# extract text from within parentheses

This finds and extracts the text between "(" and ")". When there is more
than one set of parentheses only the text in the first set is returned.
Parentheses inside the first set are kept, up to one level deep.

## Usage

``` r
text_in_parens(string_w_parens)
```

## Arguments

- string_w_parens:

  character vector of strings containing parentheses with text to be
  extracted

## Value

a character vector the same length as string_w_parens, with NA where
there are no parentheses

## Examples

``` r
# extract text from within parentheses
# based on
# https://community.rstudio.com/t/extract-text-between-brakets/43448/6
(letters_df <- data.frame(LETTERS, with_parens = paste0('(', LETTERS, ')')))
#>    LETTERS with_parens
#> 1        A         (A)
#> 2        B         (B)
#> 3        C         (C)
#> 4        D         (D)
#> 5        E         (E)
#> 6        F         (F)
#> 7        G         (G)
#> 8        H         (H)
#> 9        I         (I)
#> 10       J         (J)
#> 11       K         (K)
#> 12       L         (L)
#> 13       M         (M)
#> 14       N         (N)
#> 15       O         (O)
#> 16       P         (P)
#> 17       Q         (Q)
#> 18       R         (R)
#> 19       S         (S)
#> 20       T         (T)
#> 21       U         (U)
#> 22       V         (V)
#> 23       W         (W)
#> 24       X         (X)
#> 25       Y         (Y)
#> 26       Z         (Z)
letters_df |> dplyr::mutate(full_circle = text_in_parens(with_parens))
#>    LETTERS with_parens full_circle
#> 1        A         (A)           A
#> 2        B         (B)           B
#> 3        C         (C)           C
#> 4        D         (D)           D
#> 5        E         (E)           E
#> 6        F         (F)           F
#> 7        G         (G)           G
#> 8        H         (H)           H
#> 9        I         (I)           I
#> 10       J         (J)           J
#> 11       K         (K)           K
#> 12       L         (L)           L
#> 13       M         (M)           M
#> 14       N         (N)           N
#> 15       O         (O)           O
#> 16       P         (P)           P
#> 17       Q         (Q)           Q
#> 18       R         (R)           R
#> 19       S         (S)           S
#> 20       T         (T)           T
#> 21       U         (U)           U
#> 22       V         (V)           V
#> 23       W         (W)           W
#> 24       X         (X)           X
#> 25       Y         (Y)           Y
#> 26       Z         (Z)           Z

text_in_parens('Baltimore (MD)')
#> [1] "MD"
text_in_parens('no parentheses here')       # NA
#> [1] NA
text_in_parens('first (a) and second (b)')  # only the first, a
#> [1] "a"
text_in_parens('nested (a (b) c)')          # a (b) c
#> [1] "a (b) c"
```
