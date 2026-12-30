class Depot < Formula
  desc "Build your Docker images in the cloud"
  homepage "https://depot.dev/"
  url "https://github.com/depot/cli/archive/refs/tags/v2.103.56.tar.gz"
  sha256 "c2f03a463afe658835d0d3f014a370406b6981e0c9832960f507b93b1d8e188f"
  license "MIT"
  head "https://github.com/depot/cli.git", branch: "main"

  # Upstream sometimes creates a tag with a stable version format but does not
  # create a release on GitHub.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "2d0ef135bd68ed9a5fcba63b87a0b638c8060644da6644609d5403a575f3cb9a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0d19e11e55a12a437f9e46f0a2532f7097aaadb98645565aa9c7575295fef5bd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0d19e11e55a12a437f9e46f0a2532f7097aaadb98645565aa9c7575295fef5bd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0d19e11e55a12a437f9e46f0a2532f7097aaadb98645565aa9c7575295fef5bd"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "65c8ad63245201aa034fb1323ef66235b15299496905d898880fbf4dca974913"
    sha256 cellar: :any,                 x86_64_linux:      "94df087c914dfe37634632560cde67c01832a81ad0c80d15daac2aee4ed6b854"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/depot/cli/internal/build.Version=#{version}
      -X github.com/depot/cli/internal/build.Date=#{time.iso8601}
      -X github.com/depot/cli/internal/build.SentryEnvironment=release
    ]

    system "go", "build", *std_go_args(ldflags:), "./cmd/depot"

    generate_completions_from_executable(bin/"depot", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/depot --version")
    output = shell_output("#{bin}/depot list builds 2>&1", 1)
    assert_match "unknown project ID", output
  end
end
