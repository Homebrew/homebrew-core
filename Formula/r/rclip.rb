class Rclip < Formula
  desc "Local, offline image search for the terminal"
  homepage "https://github.com/yurijmikhalevich/rclip"
  url "https://github.com/yurijmikhalevich/rclip/archive/refs/tags/v5.0.2.tar.gz"
  sha256 "91555846266a8cee9581226735bdf0d0612dc720e198be961977c1c9e02ec26f"
  license "MIT"
  head "https://github.com/yurijmikhalevich/rclip.git", branch: "main"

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
