class Depot < Formula
  desc "Build your Docker images in the cloud"
  homepage "https://depot.dev/"
  url "https://github.com/depot/cli/archive/refs/tags/v2.103.39.tar.gz"
  sha256 "f6b3e703892ef151d88ab18627840fc2b57ee25da42253dff5f42c77d5165b96"
  license "MIT"
  head "https://github.com/depot/cli.git", branch: "main"

  # Upstream sometimes creates a tag with a stable version format but does not
  # create a release on GitHub.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "fda3c26403061affb0c48c55f57020f2e19fc069c7cdaa75981372dde90f8aac"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b1081c2b670a8a13d77e6b97a944219a722f1198f29797105fc809cc3952c54a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b1081c2b670a8a13d77e6b97a944219a722f1198f29797105fc809cc3952c54a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b1081c2b670a8a13d77e6b97a944219a722f1198f29797105fc809cc3952c54a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "afa2e73e51f8943554fe5117182c997756e28524976a4c4679f80dae69c4e9af"
    sha256 cellar: :any,                 x86_64_linux:      "a73a41eda6b30365f448f271ac347f9619623056d7acd29f2317afddec70ba2b"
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
