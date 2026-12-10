class Depot < Formula
  desc "Build your Docker images in the cloud"
  homepage "https://depot.dev/"
  url "https://github.com/depot/cli/archive/refs/tags/v2.103.44.tar.gz"
  sha256 "bc2ed63c29f91abc7ef8897f6b75227deb4f30a2b07f59fb4c22047649d260d4"
  license "MIT"
  head "https://github.com/depot/cli.git", branch: "main"

  # Upstream sometimes creates a tag with a stable version format but does not
  # create a release on GitHub.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "0874bbdd5bce01746d756af9c0a07ef1919c1906d127f4d9b30b68008e5d1532"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3fcb02333a5d37dd2274b1abd98a0797800f58a069ca6932e9b1f785570fbb03"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3fcb02333a5d37dd2274b1abd98a0797800f58a069ca6932e9b1f785570fbb03"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3fcb02333a5d37dd2274b1abd98a0797800f58a069ca6932e9b1f785570fbb03"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c9bdb7e587e2063e4a3dc1d36fbcc639a84dd99adf19b95f93f9831ad4c09366"
    sha256 cellar: :any,                 x86_64_linux:      "aaddb812f272e1591dd6aed24f98787f2d30618a3a76a9d2405f44f99b074630"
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
