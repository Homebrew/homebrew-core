class Zot < Formula
  desc "Lightweight coding agent harness written in Go"
  homepage "https://www.zot.sh/"
  url "https://github.com/patriceckhart/zot/archive/refs/tags/v0.5.11.tar.gz"
  sha256 "0629f1c8a57a3bae210435fc73657d6f17e7ee33db94fd48680f5ec67a20f05b"
  license "MIT"
  head "https://github.com/patriceckhart/zot.git", branch: "main"

  bottle do
    manifest_sha256 "708ea5da65f8b3392dd6b323acfd42898e48dbd8c8d55860610e622ceebe8491"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1f93754078547dafed09f8ae8ba055a7a918ba869279d48597ab6023cfc51bab"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1f93754078547dafed09f8ae8ba055a7a918ba869279d48597ab6023cfc51bab"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1f93754078547dafed09f8ae8ba055a7a918ba869279d48597ab6023cfc51bab"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a45c17784936fa657fc8890491a54d4b7529860fe9148d7da96506f599698e43"
    sha256 cellar: :any,                 x86_64_linux:      "48c373998fdd2e22ddc16a0b6f72a85f841d3719d308bc99df50cb7f3e08b949"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}"), "./cmd/zot"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/zot --version")
    assert_match "zot: no credential for anthropic", shell_output("#{bin}/zot rpc 2>&1", 1)
  end
end
