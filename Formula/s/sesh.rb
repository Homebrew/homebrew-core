class Sesh < Formula
  desc "Smart session manager for the terminal"
  homepage "https://github.com/joshmedeski/sesh"
  url "https://github.com/joshmedeski/sesh/archive/refs/tags/v2.38.0.tar.gz"
  sha256 "9305e6c3cb0cbd007be148c9edfb8f289bd9d0dce2ba33747df83a73c2d137f6"
  license "MIT"
  head "https://github.com/joshmedeski/sesh.git", branch: "main"

  bottle do
    manifest_sha256 "ba0cef802113235c4a79e34daeb61f019ae4630dc39124583a17a7551fdda72b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d07ac3ac57f5a4d59f7e92a45516601426e07884dbe922c5b992add2ee5303a2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ccf84473d16533aa440f2c356d92fa6a15c1cd7a6a1172bbb3778dffbb32168a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "df443900bfe65738de9fc05a0549c2cb46cbf09ca5f51fbeb28660e198c68a46"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7a39f6b4b54df7beacf6ecf39498569aa18b6d73b743bab23690f89c24de2500"
    sha256 cellar: :any,                 x86_64_linux:      "49ac720702c971fa1532747d2447126340920523d8c34e7e966f078313c8f238"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}")
    generate_completions_from_executable(bin/"sesh", shell_parameter_format: :cobra)
  end

  test do
    output = shell_output("#{bin}/sesh root 2>&1", 1)
    assert_match "No root found for session", output

    assert_match version.to_s, shell_output("#{bin}/sesh --version")
  end
end
