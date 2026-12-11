class Malcontent < Formula
  desc "Supply Chain Attack Detection, via context differential analysis and YARA"
  homepage "https://github.com/chainguard-dev/malcontent"
  url "https://github.com/chainguard-dev/malcontent/archive/refs/tags/v1.28.4.tar.gz"
  sha256 "9f435575c00747b403f7140ba3f1d83cfa97cc56bf31a53e403671ebbedf44c3"
  license "Apache-2.0"
  head "https://github.com/chainguard-dev/malcontent.git", branch: "main"

  bottle do
    manifest_sha256 "5ac57d49f397cb7842a50dbee7bdd530acde0ceac5bc41baac1177f2a3704807"
    sha256 cellar: :any, arm64_golden_gate: "989ce5a3fc8a8dda4411de31c96b1e68d976a9b1ca61b0603a5a6da824e3657b"
    sha256 cellar: :any, arm64_tahoe:       "b50af6ff3d4cb4185b99bc7a51f6a63cb712660b3320fd1c56a9e659986ca0d2"
    sha256 cellar: :any, arm64_sequoia:     "678fd1cea8a74ffc16bc5aadbef19bb915b3427dde604adf81e6fb273a48b108"
    sha256 cellar: :any, arm64_linux:       "74f58007562f8d9966aa49ef8c389a34febe9f7d6505e1a5b286feb6e5f59736"
    sha256 cellar: :any, x86_64_linux:      "d3ee99ddace3776f906b78aa3ffe0b7fbb0accb8b56fef0b4519de35bb57ba56"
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
