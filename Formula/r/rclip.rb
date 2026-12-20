class Rclip < Formula
  desc "Local, offline image search for the terminal"
  homepage "https://github.com/yurijmikhalevich/rclip"
  url "https://github.com/yurijmikhalevich/rclip/archive/refs/tags/v5.1.1.tar.gz"
  sha256 "55c616c2d3698b1fbda74c9b58ce0b1aa8b117e421e98d6f7ca0d8702abba44f"
  license "MIT"
  head "https://github.com/yurijmikhalevich/rclip.git", branch: "main"

  bottle do
    manifest_sha256 "f35f56c1da1d1cc448242ea6bbc422a4eb18b7a79b33530480f022aef291f41f"
    sha256 cellar: :any, arm64_golden_gate: "c2f9ff364a270af674cd0997ba94d47db17f11508343f76d8672f5bc377d4612"
    sha256 cellar: :any, arm64_tahoe:       "710ddf47b12df62413e1d20396925f6a0b1b27c9891ec34788019e4f674ec73f"
    sha256 cellar: :any, arm64_sequoia:     "8576cbab5691f18e82d5ead44fb1d46733c21a71eefa878d75e453773d3cbb1a"
    sha256 cellar: :any, arm64_linux:       "842614319f97312f3b3dd34dc51046a901ea69cb608a0401549840755a607261"
    sha256 cellar: :any, x86_64_linux:      "6d51a5623db2a6ee6011f895a1c20b881e05a30eb3332873e03dcff8d61f6ecc"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "libraw"
  depends_on "onnxruntime"

  on_intel do
    depends_on "nasm" => :build
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", "--no-default-features", *std_cargo_args(features: "system-libs")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/rclip --version")

    # rclip downloads its model on first use, which the test can't, so check that it gets that far
    ENV["RCLIP_DATADIR"] = testpath/"data"
    mkdir testpath/"images" do
      assert_match "cannot list the model files", shell_output("#{bin}/rclip --index-only 2>&1", 1)
    end
    assert_path_exists testpath/"data/db.sqlite3"
  end
end
