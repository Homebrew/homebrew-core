class Depot < Formula
  desc "Build your Docker images in the cloud"
  homepage "https://depot.dev/"
  url "https://github.com/depot/cli/archive/refs/tags/v2.103.53.tar.gz"
  sha256 "270a4a280367549610f90f8bcb0b3bb7fdf3cd9e4111fa08198d59dbe8b9b273"
  license "MIT"
  head "https://github.com/depot/cli.git", branch: "main"

  # Upstream sometimes creates a tag with a stable version format but does not
  # create a release on GitHub.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "8f001d45bc71ecc5a9ef207ea14cc4ed1898a1afbfba3e8b070da535a72f2b35"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3ceae232a6cf845e9961c5f974f34790fea277cb1f124ddd77453aea92b807c6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3ceae232a6cf845e9961c5f974f34790fea277cb1f124ddd77453aea92b807c6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3ceae232a6cf845e9961c5f974f34790fea277cb1f124ddd77453aea92b807c6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5b5a46e4f2cabe5f37da0cfc3eec36d0348decde448a86a93ca079adb4e88566"
    sha256 cellar: :any,                 x86_64_linux:      "fb0f51dcf7eb501f893f8918caf20b4ca45deb67530fd0206330315a317b6e5d"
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
