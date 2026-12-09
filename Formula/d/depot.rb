class Depot < Formula
  desc "Build your Docker images in the cloud"
  homepage "https://depot.dev/"
  url "https://github.com/depot/cli/archive/refs/tags/v2.103.42.tar.gz"
  sha256 "8105a462a2b5466f58b8d54ef3ab2cb5796a51df24e8624c462eb1b86f48762a"
  license "MIT"
  head "https://github.com/depot/cli.git", branch: "main"

  # Upstream sometimes creates a tag with a stable version format but does not
  # create a release on GitHub.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "a24f99f374f94e029c8e28728ffe74ab3b46e4c12137362651eff1712c080317"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "708ca929e10bc1cbef0a08885fd2d06be89a0b1ef378ee8881d209d52d7ad2b7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "708ca929e10bc1cbef0a08885fd2d06be89a0b1ef378ee8881d209d52d7ad2b7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "708ca929e10bc1cbef0a08885fd2d06be89a0b1ef378ee8881d209d52d7ad2b7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0345a0332405493936e1c0d2549430b77be80a6b4ad44301f883c225da157664"
    sha256 cellar: :any,                 x86_64_linux:      "7096a5cb5ce7cf9986a3cf8fd9ad73e8be59f6560be020205e773bf1e149987c"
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
