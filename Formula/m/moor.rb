class Moor < Formula
  desc "Nice to use pager for humans"
  homepage "https://github.com/walles/moor"
  url "https://github.com/walles/moor/archive/refs/tags/v2.20.1.tar.gz"
  sha256 "e62453d50c92845a642407551ecf96af907537a35694560367c22b6d8354e14c"
  license "BSD-2-Clause"
  head "https://github.com/walles/moor.git", branch: "master"

  bottle do
    manifest_sha256 "416b9626365660db40d0d2937fa72a17d3fbb9d31b2522e1c97a266e95f7245d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4aedea6ba08a4e9001c3ee7c8ca6d4fa4a93e7bf87032a2ab0867edc3065aef8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4aedea6ba08a4e9001c3ee7c8ca6d4fa4a93e7bf87032a2ab0867edc3065aef8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4aedea6ba08a4e9001c3ee7c8ca6d4fa4a93e7bf87032a2ab0867edc3065aef8"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d85133c99b6daea08ca03805b45c853990d8ba8eb197a62b9c4da2e55a4909da"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "163c0f39c7f1cbf5bce47900c3a3e65350533d30e4962b0f28a3bd27e0087ba9"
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
