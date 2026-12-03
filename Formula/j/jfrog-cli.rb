class JfrogCli < Formula
  desc "Command-line interface for JFrog products"
  homepage "https://docs.jfrog.com/integrations/docs/jfrog-cli"
  url "https://github.com/jfrog/jfrog-cli/archive/refs/tags/v2.136.0.tar.gz"
  sha256 "5bef7d2fd1c861733e2746d108482f87336d3c864f9aed8885850a3458c9eceb"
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
    manifest_sha256 "dbe902a4ea5cce4fa560e4da9e10248df320b52278b034f82e4e2562ca7d2b56"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d766da590c053d8b22d15521cc55e5e3731057733dcda114aa9276f7fb24e2d8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d766da590c053d8b22d15521cc55e5e3731057733dcda114aa9276f7fb24e2d8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d766da590c053d8b22d15521cc55e5e3731057733dcda114aa9276f7fb24e2d8"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "20d50365672628d09ade9f2f1774e455d0fb1a3385d1e9156805a333bf6ec594"
    sha256 cellar: :any,                 x86_64_linux:      "5ebf907c68238c256b9e6f0eef824788284cba8f8fd8223214ada804399409d9"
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
