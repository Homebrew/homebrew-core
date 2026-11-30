class Moor < Formula
  desc "Nice to use pager for humans"
  homepage "https://github.com/walles/moor"
  url "https://github.com/walles/moor/archive/refs/tags/v2.19.9.tar.gz"
  sha256 "cfbb70c2ef5663d756663d1d104af0b31f928778a2f0c0c3e4d2620cc9f33119"
  license "BSD-2-Clause"
  head "https://github.com/walles/moor.git", branch: "master"

  bottle do
    manifest_sha256 "a8a45ee2db088ef8fe2db2a928c5b5db375763fd69805331870aca2d5044592d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c99579aebf6e30a6094e8501cbe128f16328274d6fcbb333f9c7b29182fb626a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c99579aebf6e30a6094e8501cbe128f16328274d6fcbb333f9c7b29182fb626a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c99579aebf6e30a6094e8501cbe128f16328274d6fcbb333f9c7b29182fb626a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "364074128945b0e3fff3fd0f8ece94d99e836b28bef20b4fe065fd761d9ae250"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "55308c3e7251b92aa31d6360cad2d934239d5acbfe8b850fd11b9a3debe3e522"
  end

  depends_on "go" => :build

  conflicts_with "moarvm", "rakudo-star", because: "both install `moar` binaries"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.versionString=v#{version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/moor"

    # Hint for moar users to start typing "moor" instead
    bin.install "scripts/moar"

    man1.install "moor.1"
  end

  test do
    # Test piping text through moor
    (testpath/"test.txt").write <<~EOS
      tyre kicking
    EOS
    assert_equal "tyre kicking", shell_output("#{bin}/moor test.txt").strip
  end
end
