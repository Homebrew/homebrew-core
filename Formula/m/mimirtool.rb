class Mimirtool < Formula
  desc "CLI for interacting with Grafana Mimir"
  homepage "https://grafana.com/docs/mimir/latest/operators-guide/tools/mimirtool/"
  url "https://github.com/grafana/mimir.git",
        tag:      "mimir-3.2.7",
        revision: "8ee7c07863ad0692dea3cc149d2a0d2279e5a330"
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
    manifest_sha256 "2fe219e5f285b69458bcffc5af03dd022caff76425557c1474a9d4b8468b6ae4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "757b69a3251fb2876acbebaa90bf7948e748385c7d93191f44fbad43d12d377b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2bc3be715f536e1eff7823e9e3819420f3fe032a5130b18309865712cdd937cf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "badd6d02fc05e07df9a0c9dbf161bf98cccbf9ef506c3e47dfb0683ad2fda874"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "df952882aba7959405c23359d81bf8d8edb823eba7923b61b45c133988cd4608"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "10e7a17c362e0288345ed709764b7aa2c81d2dd8b6a0f86c1bdfc043259884a2"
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
