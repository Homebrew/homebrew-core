class Moor < Formula
  desc "Nice to use pager for humans"
  homepage "https://github.com/walles/moor"
  url "https://github.com/walles/moor/archive/refs/tags/v2.20.0.tar.gz"
  sha256 "7d15978d4502d3e86b7ccd0da05ee45c77af9d9f7352515341ceeb22d4177443"
  license "BSD-2-Clause"
  head "https://github.com/walles/moor.git", branch: "master"

  bottle do
    manifest_sha256 "d8814742e5388111604b97c9973f27fcd5d7e5272e645dd1dc985c8ad7f55211"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d41c5b5f4c20d1bfb5d8bc5bca5fbf08bf50695caf9539641e9df6f3d89dc213"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d41c5b5f4c20d1bfb5d8bc5bca5fbf08bf50695caf9539641e9df6f3d89dc213"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d41c5b5f4c20d1bfb5d8bc5bca5fbf08bf50695caf9539641e9df6f3d89dc213"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b293d6e67f2d5b6b55b26da9a3568c4abfe062f9bc9bbc7ca8ef44f74ff15a87"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "40fa4c3ea79a4472be257ce4779ddeeefa9bab8b914ced3bae47f31fc5de3e00"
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
