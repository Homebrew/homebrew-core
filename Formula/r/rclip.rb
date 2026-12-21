class Rclip < Formula
  desc "Local, offline image search for the terminal"
  homepage "https://github.com/yurijmikhalevich/rclip"
  url "https://github.com/yurijmikhalevich/rclip/archive/refs/tags/v5.1.3.tar.gz"
  sha256 "964c3cfe68d7407ac4652310c3300c8e5542d20bbd7fbc60807e62a5fd693a60"
  license "MIT"
  head "https://github.com/yurijmikhalevich/rclip.git", branch: "main"

  bottle do
    manifest_sha256 "0ac3239d7496658149c88fc3a64281c5d339e1aac423c418c92068c8fd44d5d6"
    sha256 cellar: :any, arm64_golden_gate: "d2fbf17a1a92075e827e017812718a2c4428c2479e4172202ab8641479c0c00b"
    sha256 cellar: :any, arm64_tahoe:       "72bbe723d162381ecfb03ba57c710761e9db82f1c412879f433fc763474002c4"
    sha256 cellar: :any, arm64_sequoia:     "b2012afaddb534517d7d2f8f51a5cedee16cab087c92bc94bf4fe1f173df1538"
    sha256 cellar: :any, arm64_linux:       "97f36db756830992382e700fc23575dd0d4f2096560b80f6459ba30f4feeb99b"
    sha256 cellar: :any, x86_64_linux:      "67da3cf543b36e861918f58e062cb15ba5485e848bf267babbe12d7f4c2b6157"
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
