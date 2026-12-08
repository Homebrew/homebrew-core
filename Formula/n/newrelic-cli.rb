class NewrelicCli < Formula
  desc "Command-line interface for New Relic"
  homepage "https://github.com/newrelic/newrelic-cli"
  url "https://github.com/newrelic/newrelic-cli/archive/refs/tags/v0.117.6.tar.gz"
  sha256 "98e6dbbe51a6f83338907990836640d822224e78a72292cd60c94904fe90d9a1"
  license "Apache-2.0"
  head "https://github.com/newrelic/newrelic-cli.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "79cd18c4700d37bd5a409041e88660b1359773b645cdca9d1dc372b2dd4f0404"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "37c8bd8c65532edf35691079b32bb96e9c2b7585eb2de1f2d8582b47afeaf9f3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2455bdf78a995e732a0f0cff61355351f323c3d04a30b218a243722128625f8c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "55204145e4638b0719250d605566bd6211c7f4236e12b987d87ef4f09014f90d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "065b736a388c8f8490fed75002af50053ab0dd895d88b737bf6f1f0dd1ee8210"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "9652aad9ebfcfc9d2df7e70c17e4a6d4fac6b901858d725fe9483e511f5b2a39"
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
