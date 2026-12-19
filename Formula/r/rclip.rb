class Rclip < Formula
  desc "Local, offline image search for the terminal"
  homepage "https://github.com/yurijmikhalevich/rclip"
  url "https://github.com/yurijmikhalevich/rclip/archive/refs/tags/v5.0.2.tar.gz"
  sha256 "91555846266a8cee9581226735bdf0d0612dc720e198be961977c1c9e02ec26f"
  license "MIT"
  head "https://github.com/yurijmikhalevich/rclip.git", branch: "main"

  bottle do
    manifest_sha256 "471b9d58537bed25119a0b43e1da4375197f2f608b36d07a4c3e26709fb4fd62"
    sha256 cellar: :any, arm64_golden_gate: "b51e81c6788c3aecd918dbc46e315e4f2f82dd9074c6a265b84d9be4c5636824"
    sha256 cellar: :any, arm64_tahoe:       "afed24db1e164159876bdfe342481b67715074eb0f76f3f44e3cba130a3e5b27"
    sha256 cellar: :any, arm64_sequoia:     "ea52479526ff900d25a32f7bbb33da7fb0a35f14f1922960baf6d29344486af3"
    sha256 cellar: :any, arm64_linux:       "4d8811af877b3cde0b9bdef721c94930ff1582f26ef95c34782d23fb4060548d"
    sha256 cellar: :any, x86_64_linux:      "6b5f912e569745dfe92748bbce6297a4e6df3fdc561ff0cee2357d82ed5da7ca"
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
