class Buildkite < Formula
  desc "Work with Buildkite from the command-line"
  homepage "https://github.com/buildkite/cli"
  url "https://github.com/buildkite/cli/archive/refs/tags/v3.78.0.tar.gz"
  sha256 "f57d0c661dcc87d138a304ca104e2e2b48d5745de9193db7f3ed4f5fdf2d6341"
  license "MIT"
  head "https://github.com/buildkite/cli.git", branch: "main"

  bottle do
    manifest_sha256 "c5f7542af0b7ddee1025b1acb65ee7c5d3ecf4c086b01a98e0d5b8a291c7d84b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "696ff4431b76fb8835a5d3f43e212ad3084e0da85e6b7289d3aa177cba439d83"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "696ff4431b76fb8835a5d3f43e212ad3084e0da85e6b7289d3aa177cba439d83"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "696ff4431b76fb8835a5d3f43e212ad3084e0da85e6b7289d3aa177cba439d83"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e8141f68b6e7c3c04ed214832eda90589c22b96b39ad154ad16d760722e1741a"
    sha256 cellar: :any,                 x86_64_linux:      "4f038611615f0db088768cad60331b446349591d346289e1f9b9b3621df9f025"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-s -w -X github.com/buildkite/cli/v3/cmd/version.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:), "."
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/buildkite --version")

    system bin/"buildkite", "config", "set", "output_format", "yaml", "--local"
    assert_equal "yaml", shell_output("#{bin}/buildkite config get output_format").strip
  end
end
