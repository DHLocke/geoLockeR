default_folders <- c("figures", "scripts", "input_data", "output_tables", "zipped_inputs", "saved_sessions")

test_that("set_up_dirs() makes the default folders", {
  root <- withr::local_tempdir()
  expect_message(set_up_dirs(root), "Created")
  expect_setequal(list.files(root), default_folders)
})

test_that("set_up_dirs() reports existing folders, leaves them alone, and makes the rest", {
  root <- withr::local_tempdir()
  dir.create(file.path(root, "figures"))
  file.create(file.path(root, "figures", "keep.txt"))

  msgs <- capture_messages(set_up_dirs(root, c("figures", "maps")))
  expect_length(msgs, 2)
  expect_match(msgs[1], "Already exists.*figures")
  expect_no_match(msgs[1], "maps")
  expect_match(msgs[2], "Created.*maps")
  expect_true(file.exists(file.path(root, "figures", "keep.txt")))
  expect_true(dir.exists(file.path(root, "maps")))
})

test_that("set_up_dirs() creates nothing when every folder exists", {
  root <- withr::local_tempdir()
  suppressMessages(set_up_dirs(root))
  msgs <- capture_messages(set_up_dirs(root))
  expect_length(msgs, 1)
  expect_match(msgs, "Already exist,")
})

test_that("set_up_dirs() stops when the project folder does not exist", {
  root <- withr::local_tempdir()
  expect_error(set_up_dirs(file.path(root, "nope")), "does not exist")
})
