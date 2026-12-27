class Lsoff < Formula
  desc "List listening TCP and UDP ports"
  homepage "https://github.com/yutat23/lsoff"
  url "https://github.com/yutat23/lsoff/archive/refs/tags/v0.1.7.tar.gz"
  sha256 "13357a333afe2b5da2ee676d9cb5197d5fc7706d36e2a70f6fbc95dbfde2c514"
  license "MIT"
  head "https://github.com/yutat23/lsoff.git", branch: "main"

  bottle do
    manifest_sha256 "b5a680fb23459ca8cc748f12112fa322838541336cc09b5028877c6d56cef4b7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f3ffc4fac1ac3a3f82104477ca844aea5acf3682c258fcfb32873520e46cf4d8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9a26aae202ad95a7835d7e3f006dbbf4f78f8effd8f336231a73f50546954241"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ee9818a6ca05594d2ee112cff981ad50ffa11150c73fc2ac19af12f5166c0758"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a27fcfcb7a769fa949cbb54e8543c3c68d455f37bd0746b1f804f4eda42c7af1"
    sha256 cellar: :any,                 x86_64_linux:      "e4e092744442f4c6973f6986ee3ada05f61c5f954175f5c7232b6cf246a21bcb"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: :goreleaser)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/lsoff --version")

    output = shell_output("#{bin}/lsoff --kill 2>&1", 2)
    assert_match "-k requires a port", output
  end
end
