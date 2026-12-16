class NewrelicCli < Formula
  desc "Command-line interface for New Relic"
  homepage "https://github.com/newrelic/newrelic-cli"
  url "https://github.com/newrelic/newrelic-cli/archive/refs/tags/v0.117.11.tar.gz"
  sha256 "3192114601f77f835cdc1348d87eabdba903d2680ce467b90c2e7e9be97a8c72"
  license "Apache-2.0"
  head "https://github.com/newrelic/newrelic-cli.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "bbc8ac23e280296591c81ef92c4c74a1a7ee2865f4178c1f083f6421b5234af3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5f695b68dca3bfbb968463f2ea7c4c1a103a7f346126c440693ccbdba0e3f699"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3877f997acb6b9f46f6836ade96f530ffbf4714bc3d6813492488b6d233c2e50"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a4d995e6875ab3b2aef7b3026cabf69af0bc53fb9f2e0a447dbcc2688ca702b6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c8b0563ec5c08d2c83c81b8cb2474b6d53f553f662251df7edcc517d4f67bea8"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "f6971b5422e8ceb019130f5e3903572494834509a6ee307a78e3789d7443f4fd"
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
