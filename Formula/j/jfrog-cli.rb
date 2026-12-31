class JfrogCli < Formula
  desc "Command-line interface for JFrog products"
  homepage "https://docs.jfrog.com/integrations/docs/jfrog-cli"
  url "https://github.com/jfrog/jfrog-cli/archive/refs/tags/v2.140.0.tar.gz"
  sha256 "21b7fcacf49fa72724d62ef0e0206dc2e78da998d17e83f1d0b16712c2b5d23f"
  license "Apache-2.0"
  head "https://github.com/jfrog/jfrog-cli.git", branch: "master"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "4294ebed68e91fb039443505bf891f23134a4e134d5c6654f145d7172dc95611"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c2291e765dd073a6c0f54fcc871bca71cb546b67f6856eee8606ddfde9fa0a91"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c2291e765dd073a6c0f54fcc871bca71cb546b67f6856eee8606ddfde9fa0a91"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c2291e765dd073a6c0f54fcc871bca71cb546b67f6856eee8606ddfde9fa0a91"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e4e163611fcb3dbb3f8f3bc3ee07d211085276e80b7d95df0f2862b5b1465ddf"
    sha256 cellar: :any,                 x86_64_linux:      "9175f9bec1b63364016964da02b0ca9b9652bf86de3f3b46e3e5e29ac07d6b83"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(output: bin/"jf")
    bin.install_symlink "jf" => "jfrog"

    generate_completions_from_executable(bin/"jf", "completion")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/jf -v")
    assert_match version.to_s, shell_output("#{bin}/jfrog -v")
    with_env(JFROG_CLI_REPORT_USAGE: "false", CI: "true") do
      assert_match "build name must be provided in order to generate build-info",
        shell_output("#{bin}/jf rt bp --dry-run --url=http://127.0.0.1 2>&1", 1)
    end
  end
end
