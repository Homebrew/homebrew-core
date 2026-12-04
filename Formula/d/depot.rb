class Depot < Formula
  desc "Build your Docker images in the cloud"
  homepage "https://depot.dev/"
  url "https://github.com/depot/cli/archive/refs/tags/v2.103.37.tar.gz"
  sha256 "4bdd2105365501844c903616015bedfbc3deac2863337af66d84b2afad875eb6"
  license "MIT"
  head "https://github.com/depot/cli.git", branch: "main"

  # Upstream sometimes creates a tag with a stable version format but does not
  # create a release on GitHub.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "6fe5d19e372da6bef9f2319d280bfa7b15987f20f1c0ffc0afb0f735d36f01e2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5ebc0410a0860ac8f9fee0e924f69311b0dd5f001672128d87a6edec2f4c0550"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5ebc0410a0860ac8f9fee0e924f69311b0dd5f001672128d87a6edec2f4c0550"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5ebc0410a0860ac8f9fee0e924f69311b0dd5f001672128d87a6edec2f4c0550"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8164c9b0634286f27d63c39c6277b72219b537a16fc4c0c6cfb0b7fae4608cc2"
    sha256 cellar: :any,                 x86_64_linux:      "bce6068f801d22b3baf77eab471544593c44818ceb3927222ed2b8f7a577ca45"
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
