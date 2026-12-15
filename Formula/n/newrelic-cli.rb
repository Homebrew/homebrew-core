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
    manifest_sha256 "8839f73aee9f1c3f1ea76d2e7c91546d53a75ca72451ec4ad3a87861a89119b2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "804b988b4c2179a6953bca58e9a49be56bc6cc58d99befcf047f304576e4ca7a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "66cc0939e5da993865665cac699481f5b8d0e602aca189202ae7dbcf20e0a4b7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5be83850cb70165586b6970bc91e39b156240cebc2766af6612f35a5f6f7bbd4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "34a68f3ff4622861b20956dace05b40d46acc3ac2db49a123dc1ca8f1ce4cdc5"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "736412870e89dab3cf7482d6c1e4e66eb65e623c903dd61cb108ccb9a33aade9"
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
