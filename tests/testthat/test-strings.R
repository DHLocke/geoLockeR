test_that("phone_it_in() formats 7 and 10 digit numbers however they are written", {
  expect_equal(
    phone_it_in(c("(123)-456-7890", "(123) 456-7890", "123.456.7890", " 123 456 7890 ", "1234567890", "456-7890"))
    , c(rep("123-456-7890", 5), "456-7890")
  )
})

test_that("phone_it_in() replaces anything that is not a phone number", {
  bad <- c("456890", "11234567890", "abcdefg", "", NA)
  expect_equal(phone_it_in(bad), rep(NA_character_, 5))
  expect_equal(phone_it_in(c(bad, "4567890"), invalid = "bad"), c(rep("bad", 5), "456-7890"))
})

test_that("text_in_parens() returns the first set of parentheses", {
  expect_equal(
    text_in_parens(c("Baltimore (MD)", "(a) and (b)", "x (a (b) c)", "()", "none", NA))
    , c("MD", "a", "a (b) c", "", NA, NA)
  )
})

test_that("str_replace_many() makes replacements in order, on vectors", {
  expect_equal(str_replace_many(c("a", "ab", NA), "a" = "b", "b" = "c"), c("c", "cc", NA))
  expect_equal(str_replace_many("colour me grey", !!!c("colour" = "color", "grey" = "gray")), "color me gray")
  expect_equal(str_replace_many("a"), "a")
})

test_that("str_replace_many() rejects replacements that are not single strings", {
  expect_error(str_replace_many("a", "a" = 1), "single strings")
  expect_error(str_replace_many("a", "a" = c("b", "c")), "single strings")
})
