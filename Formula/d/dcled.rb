class Dcled < Formula
  desc "Linux driver for dream cheeky USB message board"
  homepage "https://www.jeffrika.com/~malakai/dcled/index.html"
  url "https://www.jeffrika.com/~malakai/dcled/dcled-2.2.tgz"
  sha256 "0da78c04e1aa42d16fa3df985cf54b0fbadf2d8ff338b9bf59bfe103c2a959c6"
  license :cannot_represent

  livecheck do
    url :homepage
    regex(/href=.*?dcled[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "727d91bef5f68b865b41eac4082ca4ff6b69aa315dea127fdbec45eb70aafe4d"
    sha256 cellar: :any, arm64_golden_gate: "6d963eac82e118fb27fdf63236e2907d14b467eed6158ee937b8c0c5826d2f3c"
    sha256 cellar: :any, arm64_tahoe:       "60078c446304212b89c200e77af3fd964daf6d930cf75d3c37c2431fb386f37b"
    sha256 cellar: :any, arm64_sequoia:     "abf4353166dee458f722aaeaad91cf2a961f327c0a5007edbec59ca65826dbab"
    sha256 cellar: :any, arm64_linux:       "db0adb61e0eaa6cc7395e664e0ec9c1a1248bd801ed94b5bd97d554979001ac0"
    sha256 cellar: :any, x86_64_linux:      "f95c90d1acb2c33235100ab9b02c94647dab30969855930ac627b6c969005581"
  end

  depends_on "libusb"

  deny_network_access!

  def install
    # Fix compile with newer Clang
    if DevelopmentTools.clang_build_version >= 1403
      inreplace "Makefile", "-Wunused-variable", "-Wunused-variable -Wno-implicit-function-declaration"
    end

    system "make", "CC=#{ENV.cc}",
                   "LIBUSB_CFLAGS=-I#{formula_opt_include("libusb")}/libusb-1.0"
    system "make", "install",
                   "FONTDIR=#{share}/#{name}",
                   "INSTALLDIR=#{bin}"
  end

  test do
    system bin/"dcled", "--help"
  end
end
