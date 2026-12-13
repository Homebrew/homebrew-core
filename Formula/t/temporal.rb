class Temporal < Formula
  desc "Command-line interface for running and interacting with Temporal Server and UI"
  homepage "https://temporal.io/"
  url "https://github.com/temporalio/cli/archive/refs/tags/v1.10.2.tar.gz"
  sha256 "1a38774bbecd369c82d569b0a56792e022b6b11da75342795bbb119a891c1762"
  license "MIT"
  head "https://github.com/temporalio/cli.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "3da1b15a665349ece4b09d3baf600acb7357005fda4e4beb791ac3f39660c55c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b07df8554aca05e2ba75535e4e7fbbe55ef4dba7e7c474fcaf751d1db5250066"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c6ca8004dcb61418c7e289c4d99fe1cb66d9b9658166416b1059a2b8ba0346fd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "689b6e0271c47cb3217b1d4f4d0b9f40873cebc30a21af9144959dee9a8fe923"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "bce673627cc602fb7464d7042e19b232014a3b4cb064b0fb4d8e0f027b664757"
    sha256 cellar: :any,                 x86_64_linux:      "8f119495d927a882d4998ef94dd86067eb737794231f63e53f9f99d0a9d29986"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    v = build.head? ? "0.0.0-HEAD+#{Utils.git_short_head}" : version.to_s
    ldflags = "-X github.com/temporalio/cli/internal/temporalcli.Version=#{v}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/temporal"

    generate_completions_from_executable(bin/"temporal", shell_parameter_format: :cobra)
  end

  service do
    run [opt_bin/"temporal", "server", "start-dev"]
    keep_alive true
    error_log_path var/"log/temporal.log"
    log_path var/"log/temporal.log"
    working_dir var
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/temporal --version")

    assert_match "failed connecting to Temporal server",
      shell_output("#{bin}/temporal workflow list --address 192.0.2.0:1234 2>&1", 1)
  end
end
