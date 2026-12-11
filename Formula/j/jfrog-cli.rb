class JfrogCli < Formula
  desc "Command-line interface for JFrog products"
  homepage "https://docs.jfrog.com/integrations/docs/jfrog-cli"
  url "https://github.com/jfrog/jfrog-cli/archive/refs/tags/v2.137.0.tar.gz"
  sha256 "9275090a9a5587a664b9174d8d8e62d0f481daa9528af14adb614c64e7719503"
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
    manifest_sha256 "d316caec50f9e95bfb9a79eb62bee4b97c20fc6a0c93df0e6b917c56a634430a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "27aa67f7d6f7d8d870cb034989d63fc454043a69c6d503f50c719b03d92c8a0e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "27aa67f7d6f7d8d870cb034989d63fc454043a69c6d503f50c719b03d92c8a0e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "27aa67f7d6f7d8d870cb034989d63fc454043a69c6d503f50c719b03d92c8a0e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c6d3e3341d553468c8ed8caaf35e84280232ee5588b8d244cc3152b1cab0bf7a"
    sha256 cellar: :any,                 x86_64_linux:      "8804cfead7f06bf19cce77c07a00e7cbefa7213a8e17da7fb3caef6e1fe24cab"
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
