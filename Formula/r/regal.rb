class Regal < Formula
  desc "Linter and language server for Rego"
  homepage "https://www.openpolicyagent.org/projects/regal"
  url "https://github.com/open-policy-agent/regal/archive/refs/tags/v0.45.0.tar.gz"
  sha256 "0035f12ba8e9fa7377bcfcdd2af42d0dd3632e9074cde5a7e152581def50e608"
  license "Apache-2.0"
  head "https://github.com/open-policy-agent/regal.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "d700a2e2e126f297ec1a5d94ab10a32310f710191c2fd2ae79bdbfea0e9e47a9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a8f16c116e876421e8035d98df307d28f42775f67da816d1a877a5200b4a5d67"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a8f16c116e876421e8035d98df307d28f42775f67da816d1a877a5200b4a5d67"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a8f16c116e876421e8035d98df307d28f42775f67da816d1a877a5200b4a5d67"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2eda6e6ed5c546b93ad43859d575a8b919af0c39c79c0abc81b3f64e7e40f582"
    sha256 cellar: :any,                 x86_64_linux:      "52846cec1674e8c3865b8512649c47b615e242b884631fdf876d39458adf5f1e"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/open-policy-agent/regal/pkg/version.Version=#{version}
      -X github.com/open-policy-agent/regal/pkg/version.Commit=#{tap.user}
      -X github.com/open-policy-agent/regal/pkg/version.Timestamp=#{time.iso8601}
      -X github.com/open-policy-agent/regal/pkg/version.Hostname=#{tap.user}
    ]
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"regal", shell_parameter_format: :cobra)
  end

  test do
    (testpath/"test").mkdir

    (testpath/"test/example.rego").write <<~REGO
      package test

      import rego.v1

      default allow := false
    REGO

    output = shell_output("#{bin}/regal lint test/example.rego 2>&1")
    assert_equal "1 file linted. No violations found.", output.chomp

    assert_match version.to_s, shell_output("#{bin}/regal version")
  end
end
