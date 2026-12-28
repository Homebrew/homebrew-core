class WarmupS3Archives < Formula
  desc "Restore archived objects from the AWS S3 Glacier cold storage service"
  homepage "https://gitlab.com/philipmw/warmup-s3-archives", browsed: "2026-07-26"
  url "https://gitlab.com/philipmw/warmup-s3-archives/-/archive/v1.3.0/warmup-s3-archives-v1.3.0.tar.gz"
  sha256 "3b49f1a907cb8ea652bf897e97f16d7b06169f5dfb5abb87e71eae6572f825ea"
  license "ISC"
  head "https://gitlab.com/philipmw/warmup-s3-archives", branch: "main"

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    ENV["XDG_CONFIG_HOME"] = testpath

    # First, test that the version string of the Formula matches the version string
    # the binary claims
    assert_match version.to_s, shell_output("#{bin}/warmup-s3-archives --version 2>&1")

    # Second, test that the tool refuses to run without a config file
    assert_match "Did not find a config file",
      shell_output("#{bin}/warmup-s3-archives dummy-key 2>&1", 101)

    # Third, test that the tool reports an error if a config file with a valid-structure
    # but invalid value is used
    (testpath/"warmup-s3-archives-config.toml").write <<~EOS
      [aws_resources]
      account_id = "123456789012"
      cold_bucket_name = "cold-bucket"
      batch_manifests_bucket_name = "manifests-bucket"
      batch_reports_bucket_name = "reports-bucket"
      batch_role_arn = "arn:aws:iam::123456789012:role/batch-role"
      restore_queue_url = "https://sqs.eu-west-1.amazonaws.com/123456789012/queue"

      [initiate_restore_object]
      glacier_job_tier = "NOT-A-VALID-TIER"
    EOS
    message = "Invalid config: " \
              "initiate_restore_object.glacier_job_tier: " \
              "given retrieval tier 'NOT-A-VALID-TIER' is not valid"
    assert_match message, shell_output("#{bin}/warmup-s3-archives dummy-key 2>&1", 101)
  end
end
