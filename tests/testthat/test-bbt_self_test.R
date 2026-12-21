test_that("use", {
  if (is_beast2_installed()) {
    expect_silent(bbt_self_test())
  } else {
    expect_error(bbt_self_test())
  }
  beastier::remove_beaustier_folders()
  beastier::check_empty_beaustier_folders()
})

test_that("BEAST2 must be installed", {
  skip_on_os(c("windows", "mac"))
  # Pretend to have a home folder without BEAST2
  withr::with_envvar(c(HOME = tempfile(), XDG_DATA_HOME = NA), {
    expect_false(is_beast2_installed())
    expect_error(bbt_self_test(), "Beast2 must be installed for bbt_self_test")
  })
})
