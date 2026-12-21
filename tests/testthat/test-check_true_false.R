test_that("check_true", {
  expect_silent(check_true(TRUE))
  expect_error(check_true(FALSE), "must be `TRUE`")
  expect_error(check_true(NA), "must be `TRUE`")
  expect_error(check_true("nonsense"), "must be `TRUE`")
})
