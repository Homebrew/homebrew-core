class Rclip < Formula
  desc "Local, offline image search for the terminal"
  homepage "https://github.com/yurijmikhalevich/rclip"
  url "https://github.com/yurijmikhalevich/rclip/archive/refs/tags/v5.1.6.tar.gz"
  sha256 "4545a05dae02c985aea4da1fab08a67ffa7cae0384e55f987972904c4dbef4e3"
  license "MIT"
  head "https://github.com/yurijmikhalevich/rclip.git", branch: "main"

  bottle do
    manifest_sha256 "e0316197554945678c9b3dfe7ffdc152a09d388e412c47626e2ae928136b09f4"
    sha256 cellar: :any, arm64_golden_gate: "a41fc7856bd420fada47e663a2ac9325cda28b90b89cbbf0158005ecd7b1d6e9"
    sha256 cellar: :any, arm64_tahoe:       "d41acd072ac327db4ea0919cecce884ecc44b50367c4a3453d7e16d18d993175"
    sha256 cellar: :any, arm64_sequoia:     "f13b3c298463b8217661606e0c1b926803a2a23d749bdbe5492e0301ac52e9c0"
    sha256 cellar: :any, arm64_linux:       "82dccedf2e31ea6330a26e58110eb5eab39b32a04931910b23c68971ac398466"
    sha256 cellar: :any, x86_64_linux:      "644a9fb947b2bef823d96250d3245fa3123fb655c6b0645c3b873deefe611a76"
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
