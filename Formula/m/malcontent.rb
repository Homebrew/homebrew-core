class Malcontent < Formula
  desc "Supply Chain Attack Detection, via context differential analysis and YARA"
  homepage "https://github.com/chainguard-dev/malcontent"
  url "https://github.com/chainguard-dev/malcontent/archive/refs/tags/v1.28.3.tar.gz"
  sha256 "25cef8ecfb77f2fa5cee0f481c0b5bbb29263c83db410d7eabddc0469e8a3e6e"
  license "Apache-2.0"
  head "https://github.com/chainguard-dev/malcontent.git", branch: "main"

  bottle do
    manifest_sha256 "ef325f32f85089639b095795702ef10b0bd7013a65d995d19b672e231fd47ac0"
    sha256 cellar: :any, arm64_golden_gate: "2b79781f496b2b56b5341ba4867c9f58bb044dc1d80288e4bebbfba471bb2f47"
    sha256 cellar: :any, arm64_tahoe:       "6a08017122c23b7f334268707074aa49c475da97b9ee1f8c1a4cc373e37d7fd9"
    sha256 cellar: :any, arm64_sequoia:     "2679c17df66701b02bf74f028f252f97d91221316499ec814b93d7be86790646"
    sha256 cellar: :any, arm64_linux:       "3e7cfad3c2c15d0f6e777ee12a57a1b5d669273a5ff262694ed2bac8163e8055"
    sha256 cellar: :any, x86_64_linux:      "993b7b072593e7619fac20ffee22aee4d91295afc19ba16e7113a0c2c363298b"
  end

  depends_on "go" => :build
  depends_on "pkgconf" => :build
  depends_on "yara-x"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?

    system "go", "build", *std_go_args(ldflags: "-X main.BuildVersion=#{version}", output: bin/"mal"), "./cmd/mal"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mal --version")

    (testpath/"test.py").write <<~PYTHON
      import subprocess
      subprocess.run(["echo", "execute external program"])
    PYTHON

    assert_match "program — execute external program", shell_output("#{bin}/mal analyze #{testpath}")
  end
end
