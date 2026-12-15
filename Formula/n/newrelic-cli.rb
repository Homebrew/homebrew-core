class NewrelicCli < Formula
  desc "Command-line interface for New Relic"
  homepage "https://github.com/newrelic/newrelic-cli"
  url "https://github.com/newrelic/newrelic-cli/archive/refs/tags/v0.117.10.tar.gz"
  sha256 "0db6618b01cbc91196c3ac8513d628d3544e9f2bcf4ec7216ac7de5a94305fd3"
  license "Apache-2.0"
  head "https://github.com/newrelic/newrelic-cli.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "e8c5755324ab438ab4c30c1c026c67c6a9b32a1d3e4530ade62ece97f3a96d93"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b62d00536f30ca9c145f73b8302d2dbad872401345a913b3075bfaf427a3c251"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "53dd45e8878e9c59b02a05402ffb89418c620e174f92cec92bb114b93aa2f22e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0609c1d8aa177fe41984195ab68bfb45602d71bdcb1b279a7e8b4b72402266ad"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2c7bcacb72b1c18197312a696bca2cc6afb5edb24b10a0b8ad92e581f65d6e33"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "65f1117a0267a45c5b0b63281bab6e3c6ea2a5fde3bcad6fd0a4f6bf7781bf1f"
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
