class Libzim < Formula
  desc "Reference implementation of the ZIM specification"
  homepage "https://download.openzim.org/release/libzim/"
  url "https://github.com/openzim/libzim/archive/refs/tags/9.9.1.tar.gz"
  sha256 "e93e04278e0816bfc0e3c88575a1ec226d8e85f14b338fb12d3558f2b07a2f2d"
  license "GPL-2.0-or-later"
  compatibility_version 1

  bottle do
    manifest_sha256 "d78fecded04e314cba5a5601fc59a52e7d2f9d243763ca788eb8852aac9cff2e"
    sha256 cellar: :any, arm64_golden_gate: "bf1b4300ec718e321295a612e6ebf5d95b5a43dd3b0c9008589b15f71b7bb7db"
    sha256 cellar: :any, arm64_tahoe:       "b97f24fb5bce7e62025bd8f5d629c17aa96cdc3871b5df700ddc536b3676a630"
    sha256 cellar: :any, arm64_sequoia:     "d6a70a2e0f20d3b135bd36fa8fcf0bb3808e075d57836ec2c0b36c26080f4545"
    sha256 cellar: :any, arm64_linux:       "41d6533de282e2b482c82c76de4e9935d4ea7a5daf2111d16e1a93bec1872ff7"
    sha256 cellar: :any, x86_64_linux:      "921f03ac6c30797b1a8a910feb81b8433ae73a663e277abeeb4def6466ec182f"
  end

  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build

  depends_on "icu4c@79"
  depends_on "xapian"
  depends_on "xz"
  depends_on "zstd"

  uses_from_macos "python" => :build

  deny_network_access!

  def install
    system "meson", "setup", "build", *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <iostream>
      #include <zim/version.h>
      int main(void) {
        zim::printVersions(); // first line should print "libzim <version>"
        return 0;
      }
    CPP

    system ENV.cxx, "test.cpp", "-L#{lib}", "-lzim", "-o", "test", "-std=c++11"
    assert_match "libzim #{version}", shell_output("./test")
  end
end
