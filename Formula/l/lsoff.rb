class Lsoff < Formula
  desc "List listening TCP and UDP ports"
  homepage "https://github.com/yutat23/lsoff"
  url "https://github.com/yutat23/lsoff/archive/refs/tags/v0.1.8.tar.gz"
  sha256 "1d82823b8767ea5a996cb1cacb57fc8c327a934ef4fd33ec7e8e993986da1da9"
  license "MIT"
  head "https://github.com/yutat23/lsoff.git", branch: "main"

  bottle do
    manifest_sha256 "3fbffd59019614ec440aabf503bb8d581d22fefae92996e7401fdabb1a41035e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "35a177bbc0a62c3b9a89bbc48bb394d3a7bf6bb65dc0ced146a87140a16d132f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f58227dd0ff95d1e46aa00dcd7a4969c4dd90ebd16b96d2647030d7d5031f4d7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b8349a15632b6feab793b56a326eacfb49a8387d0b9b7ad70179ad01e12386cd"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f0e0b0d7f84bcf7b5913cfa5a674dd6ed90cbaa6cda2e731668f127b8066d79e"
    sha256 cellar: :any,                 x86_64_linux:      "f36c34ff14eefc05d2e984690da81f0bc6f36a49782a690737da629590d5b96b"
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
