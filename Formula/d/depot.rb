class Depot < Formula
  desc "Build your Docker images in the cloud"
  homepage "https://depot.dev/"
  url "https://github.com/depot/cli/archive/refs/tags/v2.103.55.tar.gz"
  sha256 "2be870f6c63ec5e585b6f374fc14b5d358760062b1a465bf9e68bda20f96ca59"
  license "MIT"
  head "https://github.com/depot/cli.git", branch: "main"

  # Upstream sometimes creates a tag with a stable version format but does not
  # create a release on GitHub.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "905fcc250db746ea06d593135beae5d70be1feab220945bb0943a0898f638273"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "780b4f88085ab6cc5555d9ec0691203845d04f4ac577da8072d3389639d37934"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "780b4f88085ab6cc5555d9ec0691203845d04f4ac577da8072d3389639d37934"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "780b4f88085ab6cc5555d9ec0691203845d04f4ac577da8072d3389639d37934"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b95c85c280e2cf027de7423d0e7103f80873ba16068719313d8f03d2f8e686b7"
    sha256 cellar: :any,                 x86_64_linux:      "3d02e5108a0b18c20ed92daf2af5e5f00d486f48844b47b1ac34d6de2745d52e"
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
