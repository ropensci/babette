test_that("use", {

  if (!beastier::is_beast2_installed()) return()

  # This test uninstalls the NS 'BEAST2' package.
  # Only do that on CI services, else a user without internet
  # suddenly finds the NS 'BEAST2' package installed and unable
  # to reinstall it
  if (!beautier::is_on_ci()) return()

  # Check to need to install NS later
  was_ns_installed <- mauricer::is_beast2_ns_pkg_installed()

  if (mauricer::is_beast2_ns_pkg_installed()) {
    mauricerinstall::uninstall_beast2_pkg("NS")
  }

  expect_error(
    check_beast2_pkgs(
      mcmc = create_mcmc_nested_sampling(),
      beast2_path = get_default_beast2_bin_path()
    ),
    "Must install 'NS' to use 'create_ns_mcmc'."
  )

  mauricerinstall::install_beast2_pkg("NS")

  expect_silent(
    check_beast2_pkgs(
      mcmc = create_mcmc_nested_sampling(),
      beast2_path = get_default_beast2_bin_path()
    )
  )

  if (!was_ns_installed) {
    mauricerinstall::uninstall_beast2_pkg("NS")
  }

  beastier::remove_beaustier_folders()
  beastier::check_empty_beaustier_folders()
})

test_that("nested sampling needs the BEAST2 binary, not the jar", {
  if (!beastier::is_beast2_installed()) return()
  if (!mauricer::is_beast2_ns_pkg_installed()) return()

  expect_silent(
    check_beast2_pkgs(
      mcmc = create_ns_mcmc(),
      beast2_path = get_default_beast2_bin_path()
    )
  )
  expect_error(
    check_beast2_pkgs(
      mcmc = create_ns_mcmc(),
      beast2_path = get_default_beast2_jar_path()
    ),
    "one must use the binary 'BEAST2' executable"
  )
})

test_that("non-nested sampling MCMC needs no BEAST2 packages", {
  expect_silent(
    check_beast2_pkgs(
      mcmc = create_mcmc(),
      beast2_path = get_default_beast2_jar_path()
    )
  )
})

test_that("nested sampling needs the NS package", {
  # A BEAST2 folder without BEAST2, hence without the NS package
  beast2_path <- file.path(tempfile(), "beast", "bin", "beast")
  expect_error(
    check_beast2_pkgs(
      mcmc = create_ns_mcmc(),
      beast2_path = beast2_path
    ),
    "Must install 'NS' to use 'create_ns_mcmc'."
  )
})
