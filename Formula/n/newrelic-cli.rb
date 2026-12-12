class NewrelicCli < Formula
  desc "Command-line interface for New Relic"
  homepage "https://github.com/newrelic/newrelic-cli"
  url "https://github.com/newrelic/newrelic-cli/archive/refs/tags/v0.117.8.tar.gz"
  sha256 "97ab7a3c72800b09eec9ea17cc0de80c76ad19599752c900443db6c00414d27e"
  license "Apache-2.0"
  head "https://github.com/newrelic/newrelic-cli.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "fee2d34e3156085c57d7fc6289da7861af8fa954650a2e8d43621f41a5f73827"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2e5b75fe7bde5ce9db0079c25ec502fabdd860b5b30038845abce71be3dc9f03"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "acff1204d8c9d8fcedad1369f7ddcca49b191fa9e8629439e6e35dc99da968bd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8dd6115913523016f799e2cdc6146180c9642f678ce6329d7c4e000a2c857e9c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "382e7888cfc5d0a09c04e8733dc83a8883c53afc049fa96239319b59799acb21"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "0787ae64b4335029d1ce1f54fb1900b241e8f2b5be81d3614c7e225ef00759da"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["PROJECT_VER"] = version
    system "make", "compile-only"
    bin.install "bin/#{OS.kernel_name.downcase}/newrelic"

    generate_completions_from_executable(bin/"newrelic", "completion", "--shell")
  end

  test do
    output = shell_output("#{bin}/newrelic config list")

    assert_match "loglevel", output
    assert_match "plugindir", output
    assert_match version.to_s, shell_output("#{bin}/newrelic version 2>&1")
  end
end
