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

test_that("abuse", {
  expect_error(
    bbt_continue(
      fasta_filename = beautier::get_beautier_path("test_output_0.fas"),
      inference_model = "nonsense",
      beast2_options = beastier::create_beast2_options()
    ),
    "'inference_model' must be a valid inference model"
  )
  expect_error(
    bbt_continue(
      fasta_filename = beautier::get_beautier_path("test_output_0.fas"),
      inference_model = beautier::create_test_inference_model(),
      beast2_options = "nonsense"
    ),
    "'beast2_options' must be a valid 'BEAST2' options object"
  )
})

test_that("show proper error when the tracelog file is missing", {
  if (!beastier::is_beast2_installed()) return()
  skip_on_os(os = "windows")

  fasta_filename <- beautier::get_beautier_path("test_output_0.fas")
  inference_model <- beautier::create_test_inference_model()
  beast2_options <- beastier::create_beast2_options()
  bbt_run_from_model(
    fasta_filename = fasta_filename,
    inference_model = inference_model,
    beast2_options = beast2_options
  )
  file.remove(inference_model$mcmc$tracelog$filename)

  # A fake BEAST2 that validates XML files correctly,
  # yet does nothing when continuing a run
  fake_beast2_path <- file.path(tempfile(), "beast")
  dir.create(dirname(fake_beast2_path), recursive = TRUE, showWarnings = FALSE)
  writeLines(
    c(
      "#!/bin/sh",
      "for arg in \"$@\"; do",
      "  if [ \"$arg\" = \"-validate\" ]; then",
      paste0(
        "    exec ", beastier::get_default_beast2_bin_path(), " \"$@\""
      ),
      "  fi",
      "done"
    ),
    fake_beast2_path
  )
  Sys.chmod(fake_beast2_path, mode = "0755")
  fake_beast2_options <- beast2_options
  fake_beast2_options$beast2_path <- fake_beast2_path
  expect_error(
    bbt_continue(
      fasta_filename = fasta_filename,
      inference_model = inference_model,
      beast2_options = fake_beast2_options
    ),
    "'mcmc\\$tracelog\\$filename' not found"
  )
  unlink(dirname(fake_beast2_path), recursive = TRUE)
  bbt_delete_temp_files(
    inference_model = inference_model,
    beast2_options = beast2_options
  )
  beastier::remove_beaustier_folders()
})
