class Mimirtool < Formula
  desc "CLI for interacting with Grafana Mimir"
  homepage "https://grafana.com/docs/mimir/latest/operators-guide/tools/mimirtool/"
  url "https://github.com/grafana/mimir.git",
        tag:      "mimir-3.2.8",
        revision: "ce524f73d6450f876f7566abe6090ee12f8e07f8"
  license "AGPL-3.0-only"
  head "https://github.com/grafana/mimir.git", branch: "main"

  # Upstream appears to use GitHub releases to indicate that a version is
  # released (and some tagged versions don't end up as a release), so it's
  # necessary to check release versions instead of tags.
  livecheck do
    url :stable
    regex(/^mimir[._-]v?(\d+(?:\.\d+)+)$/i)
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "62b0409dffcb91e2970c1bee8a4e7e7a4743c4c2c2d29ed8e98a7036c7b9997c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b7ab8f4b0000958a7e7536fd9a22995fac12023a4a17bd1cb74199aa073e4c6b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "641fc8519e72d43b2b3565262dd9b57a160a85fcaa331ebd667631e45b791261"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ec12aca2daaebfe182f09c8a60b69cc65de3c507afc24e15ddc8b7529b227f68"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "286bc7a2df09c4e4e18ac01950a687d23ef19721bba4814230ca49dd1d838651"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "723062f6a4305a81eb7896be0073ed2f564fcfd2392723b2e12743bf7e413a61"
  end

  depends_on "go" => :build

  deny_network_access!

  def install
    system "make", "BUILD_IN_CONTAINER=false", "GENERATE_FILES=false", "cmd/mimirtool/mimirtool"
    bin.install "cmd/mimirtool/mimirtool"
  end

  test do
    # Check that the version number was correctly embedded in the binary
    assert_match version.to_s, shell_output("#{bin}/mimirtool version")

    # Check that the binary runs as expected by testing the 'rules check' command
    test_rule = <<~YAML
      namespace: my_namespace
      groups:
        - name: example
          interval: 5m
          rules:
            - record: job_http_inprogress_requests_sum
              expr: sum by (job) (http_inprogress_requests)
    YAML

    (testpath/"rule.yaml").write(test_rule)

    output = shell_output("#{bin}/mimirtool rules check #{testpath}/rule.yaml 2>&1", 1)
    expected = "recording rule name does not match level:metric:operation format, must contain at least one colon"
    assert_match expected, output
  end
end
