test_that("minimal use", {
  if (!beastier::is_beast2_installed()) return()

  fasta_filename <- beautier::get_beautier_path("test_output_0.fas")
  inference_model <- beautier::create_test_inference_model()
  beast2_options <- beastier::create_beast2_options()

  bbt_out <- bbt_run_from_model(
    fasta_filename = fasta_filename,
    inference_model = inference_model,
    beast2_options = beast2_options
  )
  expect_equal(4, length(bbt_out$test_output_0_trees))
  expect_equal(4, nrow(bbt_out$estimates))
  bbt_out <- bbt_continue(
    fasta_filename = fasta_filename,
    inference_model = inference_model,
    beast2_options = beast2_options
  )
  expect_equal(7, length(bbt_out$test_output_0_trees))
  expect_equal(7, nrow(bbt_out$estimates))
  bbt_out <- bbt_continue(
    fasta_filename = fasta_filename,
    inference_model = inference_model,
    beast2_options = beast2_options
  )
  expect_equal(10, length(bbt_out$test_output_0_trees))
  expect_equal(10, nrow(bbt_out$estimates))
  bbt_delete_temp_files(
    inference_model = inference_model,
    beast2_options = beast2_options
  )
})


test_that("different lengths", {
  if (!beastier::is_beast2_installed()) return()

  fasta_filename <- beautier::get_beautier_path("test_output_0.fas")
  inference_model <- beautier::create_test_inference_model()
  beast2_options <- beastier::create_beast2_options()

  bbt_out <- bbt_run_from_model(
    fasta_filename = fasta_filename,
    inference_model = inference_model,
    beast2_options = beast2_options
  )
  expect_equal(4, length(bbt_out$test_output_0_trees))
  expect_equal(4, nrow(bbt_out$estimates))

  # Double next length
  inference_model$mcmc$chain_length <- inference_model$mcmc$chain_length * 2
  beautier::create_beast2_input_file_from_model(
    input_filename = fasta_filename,
    output_filename = beast2_options$input_filename,
    inference_model = inference_model
  )

  bbt_out <- bbt_continue(
    fasta_filename = fasta_filename,
    inference_model = inference_model,
    beast2_options = beast2_options
  )
  expect_equal(10, length(bbt_out$test_output_0_trees))
  expect_equal(10, nrow(bbt_out$estimates))
  bbt_delete_temp_files(
    inference_model = inference_model,
    beast2_options = beast2_options
  )
})

test_that("abuse: invalid inference model", {
  expect_error(
    bbt_continue(
      fasta_filename = beautier::get_beautier_path("test_output_0.fas"),
      inference_model = "nonsense",
      beast2_options = beastier::create_beast2_options()
    ),
    "'inference_model' must be a valid inference model"
  )
})

test_that("abuse: invalid BEAST2 options", {
  expect_error(
    bbt_continue(
      fasta_filename = beautier::get_beautier_path("test_output_0.fas"),
      inference_model = beautier::create_test_inference_model(),
      beast2_options = "nonsense"
    ),
    "'beast2_options' must be a valid 'BEAST2' options object"
  )
})

test_that("tracelog filename is NA", {
  if (!beastier::is_beast2_installed()) return()

  fasta_filename <- get_babette_path("anthus_aco.fas")
  # BEAST2 will create 'anthus_aco.log' in the working directory
  tracelog_filename <- "anthus_aco.log"
  inference_model <- beautier::create_test_inference_model(
    mcmc = create_test_mcmc(
      tracelog = create_test_tracelog(filename = NA)
    )
  )
  beast2_options <- beastier::create_beast2_options()

  bbt_run_from_model(
    fasta_filename = fasta_filename,
    inference_model = inference_model,
    beast2_options = beast2_options
  )
  expect_true(file.exists(tracelog_filename))
  bbt_out <- bbt_continue(
    fasta_filename = fasta_filename,
    inference_model = inference_model,
    beast2_options = beast2_options
  )
  expect_equal(7, nrow(bbt_out$estimates))

  bbt_delete_temp_files(
    inference_model = inference_model,
    beast2_options = beast2_options
  )
  file.remove(tracelog_filename)
})

test_that("abuse: tracelog file not found", {
  if (!beastier::is_beast2_installed()) return()

  fasta_filename <- beautier::get_beautier_path("test_output_0.fas")
  inference_model <- beautier::create_test_inference_model()
  beast2_options <- beastier::create_beast2_options()

  bbt_run_from_model(
    fasta_filename = fasta_filename,
    inference_model = inference_model,
    beast2_options = beast2_options
  )

  # Let babette look for the tracelog file at the wrong place
  wrong_inference_model <- inference_model
  wrong_inference_model$mcmc$tracelog$filename <- tempfile()

  # 'normalizePath' warns that the file does not exist
  expect_error(
    suppressWarnings(
      bbt_continue(
        fasta_filename = fasta_filename,
        inference_model = wrong_inference_model,
        beast2_options = beast2_options
      )
    ),
    "'mcmc\\$tracelog\\$filename' not found"
  )
  bbt_delete_temp_files(
    inference_model = inference_model,
    beast2_options = beast2_options
  )
})

test_that("abuse: trees are not parsed as a multiPhylo", {
  if (!beastier::is_beast2_installed()) return()

  fasta_filename <- beautier::get_beautier_path("test_output_0.fas")
  inference_model <- beautier::create_test_inference_model()
  beast2_options <- beastier::create_beast2_options()

  bbt_run_from_model(
    fasta_filename = fasta_filename,
    inference_model = inference_model,
    beast2_options = beast2_options
  )
  local_mocked_bindings(
    parse_beast_output_files = function(...) {
      list(trees = "not a multiPhylo", estimates = NA)
    },
    .package = "tracerer"
  )
  expect_error(
    bbt_continue(
      fasta_filename = fasta_filename,
      inference_model = inference_model,
      beast2_options = beast2_options
    ),
    "Expected out to be a multiPhylo object."
  )
  bbt_delete_temp_files(
    inference_model = inference_model,
    beast2_options = beast2_options
  )
})

test_that("abuse: number of trees in file and output differ", {
  if (!beastier::is_beast2_installed()) return()

  fasta_filename <- beautier::get_beautier_path("test_output_0.fas")
  inference_model <- beautier::create_test_inference_model()
  beast2_options <- beastier::create_beast2_options()

  bbt_run_from_model(
    fasta_filename = fasta_filename,
    inference_model = inference_model,
    beast2_options = beast2_options
  )
  local_mocked_bindings(
    parse_beast_output_files = function(...) {
      # One tree only, where the treelog file has more trees
      list(trees = c(ape::rcoal(3)), estimates = NA)
    },
    .package = "tracerer"
  )
  expect_error(
    bbt_continue(
      fasta_filename = fasta_filename,
      inference_model = inference_model,
      beast2_options = beast2_options
    ),
    "Expected n_trees_in_files to be equal to n_trees_in_output"
  )
  bbt_delete_temp_files(
    inference_model = inference_model,
    beast2_options = beast2_options
  )
})
