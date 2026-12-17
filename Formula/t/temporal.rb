class Temporal < Formula
  desc "Command-line interface for running and interacting with Temporal Server and UI"
  homepage "https://temporal.io/"
  url "https://github.com/temporalio/cli/archive/refs/tags/v1.11.0.tar.gz"
  sha256 "f0995f07850bb44a0dff6617557753f8198ff4357969fc190e5f4c726315f4b6"
  license "MIT"
  head "https://github.com/temporalio/cli.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "21796a22aac1fb83550cc6bac92015161f9042e4a9d4d99bd0e31511ef156830"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "96e570a422092737d91ff3df2f068e8bb0759a82ea72b5760479e868f5e83487"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c802767659726211294dc75ad24d190d6a4c425aac46c06569a0ce08d930c6d9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3d4cbf8a03e23f3d376b808779f1594184c10261a2dcc66a6703d9f0dff8db3c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "56e23e6abf65bb26e48c07ebce62644afc4489d16ea8abba4a1fb730cd40b7c5"
    sha256 cellar: :any,                 x86_64_linux:      "87f686ca19453fc4914e67eb35d83e74567d7105cdc43e47f2ca285671403796"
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
