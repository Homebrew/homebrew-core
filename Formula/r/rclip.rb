class Rclip < Formula
  desc "Local, offline image search for the terminal"
  homepage "https://github.com/yurijmikhalevich/rclip"
  url "https://github.com/yurijmikhalevich/rclip/archive/refs/tags/v5.1.2.tar.gz"
  sha256 "9f878be4e4f83be6518e594f910ef3a9f2e01cd8ae9436bfebb236b820ce1e71"
  license "MIT"
  head "https://github.com/yurijmikhalevich/rclip.git", branch: "main"

  bottle do
    manifest_sha256 "23954205e8ee883751e4ff09e3dece5700d40639ba07532f4ef597677b7cf5b5"
    sha256 cellar: :any, arm64_golden_gate: "928945de850d321209e0a3402f16d7366d2cc32597a4110142d45823b8b6b6f3"
    sha256 cellar: :any, arm64_tahoe:       "723d900b013b53603736cadc278446a8dd15654c4dfcdfd1340c4b3f42a626d5"
    sha256 cellar: :any, arm64_sequoia:     "bad052397ee7ddf075d63431316975bb43517cc17b622bfee20bba22e9235e32"
    sha256 cellar: :any, arm64_linux:       "c41feb8d8c9b4bcb98b34ff9a319168f17bf61271e5259d672972d153cec6ff7"
    sha256 cellar: :any, x86_64_linux:      "8d40b24beca7b88dac7cfa50ab38416f1c45146bf30cc3688979d44e57ec3b6b"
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
