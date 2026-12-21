test_that("check_true", {
  expect_silent(babette:::check_true(TRUE))
  expect_error(babette:::check_true(FALSE), "`TRUE`")
  expect_error(babette:::check_true(NA), "`TRUE`")
  expect_error(babette:::check_true("nonsense"), "`TRUE`")
})

test_that("check_false", {
  expect_silent(babette:::check_false(FALSE))
  expect_error(babette:::check_false(TRUE), "`FALSE`")
  expect_error(babette:::check_false(NA), "`FALSE`")
  expect_error(babette:::check_false("nonsense"), "`FALSE`")
})
