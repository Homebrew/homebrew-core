class NewrelicCli < Formula
  desc "Command-line interface for New Relic"
  homepage "https://github.com/newrelic/newrelic-cli"
  url "https://github.com/newrelic/newrelic-cli/archive/refs/tags/v0.117.2.tar.gz"
  sha256 "300f8094c75471af11e72aace6f01200a51acf1477475eb8b44b8a0b828bad6d"
  license "Apache-2.0"
  head "https://github.com/newrelic/newrelic-cli.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "afa98bdec53bcec3a47691fcb42ac0ea18780fd7c013c0794e47575df2625490"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "acd47ff1cb9aa58aead324a14b5532d5e73cac1463d04f4f4166b09a5a31f003"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4f3bd22224a0bcd46b056d34821eb3d012c5cfaf8ec0e3f0274ec4f58767d1c7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1ef944618086ca32391689b16a4ba3f97f06a08ad82bfa9997aa538be97f2541"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "aa30a30835f6b04bbf2c15f73657c8d47ff0b21ff823b52649cb344182f5969d"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "403065733bd6c94590df1d1c7e60e3232c005e9ec932b72a4a2781ec7b291838"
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
