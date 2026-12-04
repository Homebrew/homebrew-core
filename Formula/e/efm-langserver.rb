class EfmLangserver < Formula
  desc "General purpose Language Server"
  homepage "https://github.com/mattn/efm-langserver"
  url "https://github.com/mattn/efm-langserver/archive/refs/tags/v0.0.58.tar.gz"
  sha256 "0e3c111ce6b2382703482c027439cc0a7df12f94acd0de2d087d323e9acd8049"
  license "MIT"
  head "https://github.com/mattn/efm-langserver.git", branch: "master"

  bottle do
    manifest_sha256 "4cfcb7686dd30416cfb864eb96cf9ca64f37db82404449a116fd6d174515a329"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "dc8598164efb88063ad84574a8185d84e57a93968b38d13469769d335c28045b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "dc8598164efb88063ad84574a8185d84e57a93968b38d13469769d335c28045b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "dc8598164efb88063ad84574a8185d84e57a93968b38d13469769d335c28045b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f2dfd957a89f397731d6feceaa8c512bbee9b23cf0baf7bbf6fc072e3ece518e"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "033e56f9fe235c6bf51a0cdbdf3c6d263f99803b00954735635d00700e12d931"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
  end

  test do
    (testpath/"config.yml").write <<~YAML
      version: 2
      root-markers:
        - ".git/"
      languages:
        python:
          - lint-command: "flake8 --stdin-display-name ${INPUT} -"
            lint-stdin: true
    YAML
    output = shell_output("#{bin}/efm-langserver -c #{testpath}/config.yml -d")
    assert_match "version: 2", output
    assert_match "lint-command: flake8 --stdin-display-name ${INPUT} -", output
  end
end
