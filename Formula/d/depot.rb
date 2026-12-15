class Depot < Formula
  desc "Build your Docker images in the cloud"
  homepage "https://depot.dev/"
  url "https://github.com/depot/cli/archive/refs/tags/v2.103.50.tar.gz"
  sha256 "071d4d8ee1cc9e338d55f8410ac75efc5e296b4fe9cb31d85e86455772b93d14"
  license "MIT"
  head "https://github.com/depot/cli.git", branch: "main"

  # Upstream sometimes creates a tag with a stable version format but does not
  # create a release on GitHub.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "25f8a3b92ec33f2363953068d1cd91c9ec0108ca7b759c9df5a4527e052a3988"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2b39b0071c993df4991e0061250563a3bb835cc10e0d3cdf4cf9a649ddb26ebf"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2b39b0071c993df4991e0061250563a3bb835cc10e0d3cdf4cf9a649ddb26ebf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2b39b0071c993df4991e0061250563a3bb835cc10e0d3cdf4cf9a649ddb26ebf"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2d7f7011c7bab9353482691f610f959d109ef40a1529415a133f0a13726023a8"
    sha256 cellar: :any,                 x86_64_linux:      "396d1822bd3a68a5b2d3c9d5c0daaebd9628af1f39d4029dfd267d302501ebfb"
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
