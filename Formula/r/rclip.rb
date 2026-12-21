class Rclip < Formula
  desc "Local, offline image search for the terminal"
  homepage "https://github.com/yurijmikhalevich/rclip"
  url "https://github.com/yurijmikhalevich/rclip/archive/refs/tags/v5.1.4.tar.gz"
  sha256 "bf314abe928a301d346d62fb6c6d3228f6dd96ec70756c7389011275ba6d6575"
  license "MIT"
  head "https://github.com/yurijmikhalevich/rclip.git", branch: "main"

  bottle do
    manifest_sha256 "b436871638791167d1ce34d7d7f5667aa939e84132bf49d68375fac99530e6e0"
    sha256 cellar: :any, arm64_golden_gate: "c826ebc6b382afe61a0405875c68a70427ec0976521f2542c932ff83dca614ac"
    sha256 cellar: :any, arm64_tahoe:       "33decb31c694c8339e042c1da289800925d1ae87d236fcaa752a6b2bb08a1436"
    sha256 cellar: :any, arm64_sequoia:     "30b0a8dfad336666400dcf0e667d6e6a1c67d36bb11475e3de7d5d4ed9df683f"
    sha256 cellar: :any, arm64_linux:       "7490eab0cbe6e2c5a2c6e991eb6e17fab2f419b83069aa629c610e6161bfeeeb"
    sha256 cellar: :any, x86_64_linux:      "58c7193f29e17358d2a46b3cd1b4dbcd9b5f565449676beb47d8d652dd031473"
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
