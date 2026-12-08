class Depot < Formula
  desc "Build your Docker images in the cloud"
  homepage "https://depot.dev/"
  url "https://github.com/depot/cli/archive/refs/tags/v2.103.40.tar.gz"
  sha256 "fc5860ecd45e3999c042266224967fe1ea00ec7099029df541b70e50600fd3e2"
  license "MIT"
  head "https://github.com/depot/cli.git", branch: "main"

  # Upstream sometimes creates a tag with a stable version format but does not
  # create a release on GitHub.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "b30c8a4ead65699ed19899b06fcf808b335b6d1cbfcdc7fe2a96f89f698f86e9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3726273693f073e9edc98ea27808b715bd7b7dcaf1e440aeb3e83edf35edffd5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3726273693f073e9edc98ea27808b715bd7b7dcaf1e440aeb3e83edf35edffd5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3726273693f073e9edc98ea27808b715bd7b7dcaf1e440aeb3e83edf35edffd5"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "470c7bc34b05639f4d46a750d419629b9117aed8915a978ea2b4c55517034f81"
    sha256 cellar: :any,                 x86_64_linux:      "a638ae3e8b2c816f20bf50f6f71ea4747f8446d781f9aeea0880bb39c3e7e55b"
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
