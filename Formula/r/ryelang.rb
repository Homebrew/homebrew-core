class Ryelang < Formula
  desc "Rye is a homoiconic programming language focused on fluid expressions"
  homepage "https://ryelang.org/"
  url "https://github.com/refaktor/rye/archive/refs/tags/v0.2.85.tar.gz"
  sha256 "a5a34c4f6ef6b2a1665c469d1d22817e3d37eae2c2e6c4a7ebd75d5ee9811967"
  license "BSD-3-Clause"
  head "https://github.com/refaktor/rye.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "34384037b4c97318abf09946485f282f7072e419625f5aaff20c35d57871fbb4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3f68019a16c7625063091c18ef52a628bb452b70a915743374d03b19ef7bab68"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "12d3a5142e7cbae2b93d1ee2e88fbdba48fa5c94de719a070b2d8fbcc04ecc9b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "819fc547b038558b1033e31d98965102182decba6acf3ab78100ca85e01a8820"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b969857930bdea5b46565a465e78a5cee6350c27c08d6b55b5b24ca1d9c79c9c"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "dd6aa8410a872df139dddf6499f4634669c5c9779bbbbfe521d1c50340221b97"
  end

  depends_on "go" => :build

  conflicts_with "rye", because: "both install `rye` binaries"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = OS.mac? ? "1" : "0"

    ldflags = %W[-X github.com/refaktor/rye/runner.Version=#{version}]

    system "go", "build", *std_go_args(ldflags:, output: bin/"rye")
    bin.install_symlink "rye" => "ryelang" # for backward compatibility
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/rye --version")

    (testpath/"hello.rye").write <<~RYE
      "Hello World" .replace "World" "Mars" |print
      "12 8 12 16 8 6" .load .unique .sum |print
    RYE
    assert_path_exists testpath/"hello.rye"
    output = shell_output("#{bin}/rye hello.rye 2>&1")
    assert_match "Hello Mars\n42", output.strip
  end
end
