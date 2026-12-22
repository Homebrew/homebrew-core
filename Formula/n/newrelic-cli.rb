class NewrelicCli < Formula
  desc "Command-line interface for New Relic"
  homepage "https://github.com/newrelic/newrelic-cli"
  url "https://github.com/newrelic/newrelic-cli/archive/refs/tags/v0.118.0.tar.gz"
  sha256 "c6edf2f87cb900dd9aa977808d90c5ae47a00256edc618374f8d86e4051bedf3"
  license "Apache-2.0"
  head "https://github.com/newrelic/newrelic-cli.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "a70f13f00cc3007bb265c92b49d7cbd0cb5e61ca2cb73fc60002983221c17394"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ccb3aae8ca058add8cf0c70789feb254a45488fd365b1c2fb13b7ce670621c57"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5ca40d834bfaacc0f1c03a0b0488d455613f8d8fd270229b6bde0e137ab6e6b1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0c629a3c8c42a4f2b9aabf140cb3a8ff25f02a4f35c64b3c40e5c16beea70aee"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4539f0c0cd9051f6a027f1b25436677282d183e7d4d0e2e6793302fb89621dd0"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "13f6f46671a6cb5fe759d68282df0dada91a9f0f09dd92d616dd6c1677e05ec5"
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
