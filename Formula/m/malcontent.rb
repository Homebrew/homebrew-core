class Malcontent < Formula
  desc "Supply Chain Attack Detection, via context differential analysis and YARA"
  homepage "https://github.com/chainguard-dev/malcontent"
  url "https://github.com/chainguard-dev/malcontent/archive/refs/tags/v1.28.5.tar.gz"
  sha256 "053429a9c9b9bee2169db0aae4db59253e3be235b35e4cf8a94644e61b4d9275"
  license "Apache-2.0"
  head "https://github.com/chainguard-dev/malcontent.git", branch: "main"

  bottle do
    manifest_sha256 "946075346d9d98fd77ff4093d7d12bcb1d5f4f72634688d7016d08c1f84e42a2"
    sha256 cellar: :any, arm64_golden_gate: "9bcae845f7c91338000093f5f7281d51d314a32d66894194359a24e599b234c0"
    sha256 cellar: :any, arm64_tahoe:       "c5e04e9c9625cbfc9cee6f4648eb7af9b284f2e181e365349e51c4b1c98f5376"
    sha256 cellar: :any, arm64_sequoia:     "2e17e2c4014520f3c64725f7f2a32d9e96aa164aed34f9c3fdf1ed03601c8b64"
    sha256 cellar: :any, arm64_linux:       "d84f73b2cdc81b445c1abb92f0bb8a94a161b598ceaa2b2586cd3745ae1abf70"
    sha256 cellar: :any, x86_64_linux:      "18331c837f382976a1fc53dbf5a990b73b27f3e2de4736012a47531c7a099527"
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
