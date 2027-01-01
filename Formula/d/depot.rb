class Depot < Formula
  desc "Build your Docker images in the cloud"
  homepage "https://depot.dev/"
  url "https://github.com/depot/cli/archive/refs/tags/v2.103.57.tar.gz"
  sha256 "c2d79e006b1359f49de2d6f9dc5cee3fcd1c4201dca2ef7dd5985b5bb323fe3e"
  license "MIT"
  head "https://github.com/depot/cli.git", branch: "main"

  # Upstream sometimes creates a tag with a stable version format but does not
  # create a release on GitHub.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "f8fcfeb176d604c8758767134a62abb9c5068ccc24af1593bf17104c395fe2ae"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1c775af424ddcce0422944d69f55ae199318b237ba53718cfda5c2d83aebd94b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1c775af424ddcce0422944d69f55ae199318b237ba53718cfda5c2d83aebd94b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1c775af424ddcce0422944d69f55ae199318b237ba53718cfda5c2d83aebd94b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "631c0909db654a03f9d21b4b38f30c5d20636157339989efb42eb43cf058d98d"
    sha256 cellar: :any,                 x86_64_linux:      "5972d36c6c410c63ed34640b22e6526cfeb32b9b25f29dbd4b75bd08024e2fa5"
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
