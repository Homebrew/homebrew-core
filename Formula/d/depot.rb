class Depot < Formula
  desc "Build your Docker images in the cloud"
  homepage "https://depot.dev/"
  url "https://github.com/depot/cli/archive/refs/tags/v2.103.48.tar.gz"
  sha256 "95c7d8432672eda5a7c67f3e1faf19be41a6aac43962e0d7a4a69f58e3a0b22a"
  license "MIT"
  head "https://github.com/depot/cli.git", branch: "main"

  # Upstream sometimes creates a tag with a stable version format but does not
  # create a release on GitHub.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "f6fb3f6cadc5d821961e89bfd27224dde7178cd226bca9b921a2e9f32bc4d7c8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "dfe26bec16ccadb7c0ac677c4263a169762807eaa67e1898b193a156a63adf83"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "dfe26bec16ccadb7c0ac677c4263a169762807eaa67e1898b193a156a63adf83"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "dfe26bec16ccadb7c0ac677c4263a169762807eaa67e1898b193a156a63adf83"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a832e73a6e5cf32ad9904d3b3d06e9c60b5d83cf66cc1790417c102ad47c3414"
    sha256 cellar: :any,                 x86_64_linux:      "3a4f6e6aa3f35b7bb95a2e15e25b4071c6821f4b6dc32dbeaf83d368da6de06c"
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
