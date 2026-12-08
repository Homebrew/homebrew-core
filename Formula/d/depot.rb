class Depot < Formula
  desc "Build your Docker images in the cloud"
  homepage "https://depot.dev/"
  url "https://github.com/depot/cli/archive/refs/tags/v2.103.41.tar.gz"
  sha256 "41b3e3db32f91107330ac218bf4abc0c307676cdd1d683cdc04d710b99491b05"
  license "MIT"
  head "https://github.com/depot/cli.git", branch: "main"

  # Upstream sometimes creates a tag with a stable version format but does not
  # create a release on GitHub.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "3018e20824639e2c33f256fa9a6b88bb7bac522dc37f5f1a1796616741841928"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bc9c7b4eb696f04f44b8e5c396e4ab572699541288f2adf364ff525f0d4d4c10"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bc9c7b4eb696f04f44b8e5c396e4ab572699541288f2adf364ff525f0d4d4c10"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bc9c7b4eb696f04f44b8e5c396e4ab572699541288f2adf364ff525f0d4d4c10"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a114b7075482f4fa5eb3d1358821a28dfbe939d7589f9b48678cf7b528124d61"
    sha256 cellar: :any,                 x86_64_linux:      "a085e28d8010f513c0332198b0fdfca517041c3cb3044c43cbfcfc92415f9fa0"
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
