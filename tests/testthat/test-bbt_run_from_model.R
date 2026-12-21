test_that("minimal use", {
  if (!beastier::is_beast2_installed()) return()

  beastier::remove_beaustier_folders()
  beastier::check_empty_beaustier_folders()

  inference_model <- beautier::create_test_inference_model()
  beast2_options <- create_beast2_options()

  bbt_out <- bbt_run_from_model(
    fasta_filename = get_babette_path("anthus_aco.fas"),
    inference_model = inference_model,
    beast2_options = beast2_options
  )
  expect_equal(4, length(bbt_out$anthus_aco_trees))
  expect_equal(4, nrow(bbt_out$estimates))
  bbt_delete_temp_files(
    inference_model = inference_model,
    beast2_options = beast2_options
  )
  beastier::remove_beaustier_folders()
  beastier::check_empty_beaustier_folders()
})

test_that("minimal use with BEAUti shorthand", {
  if (!beastier::is_beast2_installed()) return()

  inference_model <- beautier::create_test_inference_model(
    mcmc = create_test_mcmc(
      tracelog = create_test_tracelog(filename = NA),
      treelog = create_test_treelog("$(tree).trees")
    )
  )
  beast2_options <- create_beast2_options()

  expect_silent(
    bbt_run_from_model(
      fasta_filename = get_babette_path("anthus_aco.fas"),
      inference_model = inference_model,
      beast2_options = beast2_options
    )
  )
  bbt_delete_temp_files(
    inference_model = inference_model,
    beast2_options = beast2_options
  )

  beastier::remove_beaustier_folders()
  beastier::check_empty_beaustier_folders()
})

test_that("use, nested sampling", {
  if (!beastier::is_beast2_installed()) return()
  skip_on_os("windows")
  if (!mauricer::is_beast2_ns_pkg_installed()) return()

  beastier::remove_beaustier_folders()
  beastier::check_empty_beaustier_folders()

  inference_model <- create_inference_model(
    mcmc = beautier::create_test_ns_mcmc()
  )
  beast2_options <- create_beast2_options(
    beast2_path = get_default_beast2_bin_path()
  )

  out <- bbt_run_from_model(
    fasta_filename = get_babette_path("anthus_aco.fas"),
    inference_model = inference_model,
    beast2_options = beast2_options
  )
  expect_true("ns" %in% names(out))
  bbt_delete_temp_files(
    inference_model = inference_model,
    beast2_options = beast2_options
  )

  beastier::remove_beaustier_folders()
  beastier::check_empty_beaustier_folders()
})

test_that("abuse", {
  beastier::remove_beaustier_folders()
  beastier::check_empty_beaustier_folders()

  expect_error(
    bbt_run_from_model(
      fasta_filename = get_babette_path("anthus_aco.fas"),
      inference_model = "nonsense"
    ),
    "'inference_model' must be a valid inference model"
  )
  expect_error(
    bbt_run_from_model(
      fasta_filename = get_babette_path("anthus_aco.fas"),
      beast2_options = "nonsense"
    ),
    "'beast2_options' must be a valid 'BEAST2' options object"
  )

  beastier::remove_beaustier_folders()
  beastier::check_empty_beaustier_folders()
})

test_that("creates files", {
  if (!beastier::is_beast2_installed()) return()

  beastier::remove_beaustier_folders()
  beastier::check_empty_beaustier_folders()

  inference_model <- create_test_inference_model()
  beast2_options <- create_beast2_options()

  bbt_out <- bbt_run_from_model(
    fasta_filename = get_babette_path("anthus_aco.fas"),
    inference_model = inference_model,
    beast2_options = beast2_options
  )
  expect_true(file.exists(inference_model$mcmc$tracelog$filename))
  expect_true(file.exists(inference_model$mcmc$screenlog$filename))
  expect_true(file.exists(inference_model$mcmc$screenlog$filename))
  expect_true(file.exists(beast2_options$output_state_filename))
  bbt_delete_temp_files(
    inference_model = inference_model,
    beast2_options = beast2_options
  )

  beastier::remove_beaustier_folders()
  beastier::check_empty_beaustier_folders()
})

test_that("use, sub-sub-subfolder", {
  if (!beastier::is_beast2_installed()) return()

  beastier::remove_beaustier_folders()
  beastier::check_empty_beaustier_folders()

  mcmc <- beautier::create_test_mcmc(
    tracelog = create_test_tracelog(
      filename = file.path(
        tempfile(), "a", "b", "c", "tracelog.csv"
      )
    ),
    screenlog = create_test_screenlog(
      filename = file.path(
        tempfile(), "d", "e", "f", "screenlog.txt"
      )
    ),
    treelog = create_test_treelog(
      filename = file.path(
        tempfile(), "g", "h", "i", "treelog.trees"
      )
    )
  )
  beast2_options <- create_beast2_options(
    output_state_filename = file.path(
      tempdir(), "j", "k", "l", "final.xml.state"
    ),
    verbose = TRUE
  )
  inference_model <- create_inference_model(mcmc = mcmc)

  bbt_out <- bbt_run_from_model(
    fasta_filename = get_babette_path("anthus_aco.fas"),
    inference_model = inference_model,
    beast2_options = beast2_options
  )
  # Checked: this does work on Linux
  expect_true(file.exists(mcmc$tracelog$filename))
  expect_true(file.exists(mcmc$screenlog$filename))
  expect_true(file.exists(mcmc$screenlog$filename))
  expect_true(file.exists(beast2_options$output_state_filename))
  bbt_delete_temp_files(
    inference_model = inference_model,
    beast2_options = beast2_options
  )

  beastier::remove_beaustier_folders()
  beastier::check_empty_beaustier_folders()
})

test_that("Run CBS tree prior with too few taxa must give clear error", {
  if (!beautier::is_on_ci()) return()
  if (!beastier::is_beast2_installed()) return()

  expect_error(
    bbt_run_from_model(
      fasta_filename = get_beautier_path("anthus_aco_sub.fas"),
      create_inference_model(
        tree_prior = create_cbs_tree_prior(
          group_sizes_dimension = 123
        )
      )
    ),
    "'group_sizes_dimension' .* must be less than the number of taxa"
  )

  beastier::remove_beaustier_folders()
  beastier::check_empty_beaustier_folders()
})

test_that("use, nested sampling, in custom folder", {
  skip_on_os("windows")
  if (!beautier::is_on_ci()) return()
  skip_if_offline()

  beastier::remove_beaustier_folders()
  beastier::check_empty_beaustier_folders()

  # Cannot use tempfile on Travis CI
  beast2_folder <- file.path(
    rappdirs::user_cache_dir(),
    basename(tempfile(pattern = "babette_"))
  )
  beastierinstall::install_beast2(folder_name = beast2_folder)
  if (!mauricer::is_beast2_ns_pkg_installed(beast2_folder = beast2_folder)) {
    mauricerinstall::install_beast2_pkg(
      name = "NS",
      beast2_folder = beast2_folder
    )
}
  inference_model <- beautier::create_test_ns_inference_model()
  beast2_options <- create_beast2_options(
    beast2_path = get_default_beast2_bin_path(beast2_folder = beast2_folder)
  )
  expect_silent(
    bbt_run_from_model(
      fasta_filename = get_babette_path("anthus_aco.fas"),
      inference_model = inference_model,
      beast2_options = beast2_options
    )
  )
  bbt_delete_temp_files(
    inference_model = inference_model,
    beast2_options = beast2_options
  )

  beastier::remove_beaustier_folders()
  beastier::check_empty_beaustier_folders()
})

test_that("bbt_run_from_model errors when tipdates file does not exist", {
  inference_model <- beautier::create_test_inference_model()

  # Force a non-existent tipdates file
  inference_model$tipdates_filename <- tempfile()
  unlink(inference_model$tipdates_filename)

  beast2_options <- create_beast2_options()

  expect_error(
    bbt_run_from_model(
      fasta_filename = get_babette_path("anthus_aco.fas"),
      inference_model = inference_model,
      beast2_options = beast2_options
    ),
    "Tipdating filename not found"
  )
})


test_that("bbt_run_from_model accepts tipdates_filename if file exists", {
  skip_on_ci()
  if (!beastier::is_beast2_installed()) return()

  inference_model <- beautier::create_test_inference_model(
    tipdates_filename = beautier::get_beautier_path(
      "babette_issue_108_tipdates.txt"
    )
  )

  expect_silent(
    bbt_run_from_model(
      fasta_filename = get_babette_path("anthus_aco.fas"),
      inference_model = inference_model,
      beast2_options = create_beast2_options()
    )
  )
})

test_that("abuse: trees are not parsed as a multiPhylo", {
  if (!beastier::is_beast2_installed()) return()

  inference_model <- beautier::create_test_inference_model()
  beast2_options <- create_beast2_options()
  local_mocked_bindings(
    parse_beast_output_files = function(...) {
      list(trees = "not a multiPhylo", estimates = NA)
    },
    .package = "tracerer"
  )
  expect_error(
    bbt_run_from_model(
      fasta_filename = get_babette_path("anthus_aco.fas"),
      inference_model = inference_model,
      beast2_options = beast2_options
    ),
    "out\\[\\[1\\]\\] should be multiPhylo."
  )
  bbt_delete_temp_files(
    inference_model = inference_model,
    beast2_options = beast2_options
  )
})

test_that("abuse: number of trees in file and output differ", {
  if (!beastier::is_beast2_installed()) return()

  inference_model <- beautier::create_test_inference_model()
  beast2_options <- create_beast2_options()
  local_mocked_bindings(
    parse_beast_output_files = function(...) {
      # One tree only, where the treelog file has more trees
      list(trees = c(ape::rcoal(3)), estimates = NA)
    },
    .package = "tracerer"
  )
  expect_error(
    bbt_run_from_model(
      fasta_filename = get_babette_path("anthus_aco.fas"),
      inference_model = inference_model,
      beast2_options = beast2_options
    ),
    "n_trees_in_file should be equal to n_trees_in_output."
  )
  bbt_delete_temp_files(
    inference_model = inference_model,
    beast2_options = beast2_options
  )
})
