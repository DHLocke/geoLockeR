test_that("fia_decode() adds species, forest type, and county names", {
  local_fia()
  trees <- fia_decode(fia_read("TREE", "MD"))
  expect_equal(nrow(trees), 4)
  expect_equal(trees$SPCD_COMMON_NAME, c("white oak", "red maple", "white oak", "red maple"))
  expect_equal(trees$COUNTYNM[4], "Baltimore city")
  expect_equal(which(names(trees) == "SPCD_COMMON_NAME"), which(names(trees) == "SPCD") + 1)

  # a missing code, and one that is not in the reference table
  conditions <- fia_decode(fia_read("COND", "MD"))
  expect_equal(is.na(conditions$FORTYPCD_LABEL), c(FALSE, TRUE, FALSE, TRUE, TRUE))
})

test_that("ufia_decode() matches codes stored as 40.0, and can be run twice", {
  local_ufia()
  conditions <- ufia_decode(ufia_read("ID_COND"))
  expect_equal(conditions$OWNGRPCD_LABEL, c("Private", "Private", "Public"))
  expect_equal(ufia_decode(conditions), conditions)
})

test_that("overrides replace the usual reference table", {
  local_ufia()
  df <- data.frame(IS_PLANTED = c(1, 2, NA))
  override <- data.frame(code_col = "IS_PLANTED", ref_table = "REF_SEEDLING_PLANTED", ref_key = "VALUE")
  expect_equal(ufia_decode(df)$IS_PLANTED_LABEL, c("TREE_PLANTED 1", "TREE_PLANTED 2", NA))
  expect_equal(ufia_decode(df, overrides = override)$IS_PLANTED_LABEL, c("SEEDLING_PLANTED 1", "SEEDLING_PLANTED 2", NA))
})

test_that("the maps of codes have one row for each", {
  expect_equal(anyDuplicated(ufia_ref_map$code_col), 0)
  expect_equal(anyDuplicated(fia_ref_map$code_col), 0)
})
