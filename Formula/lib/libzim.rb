class Libzim < Formula
  desc "Reference implementation of the ZIM specification"
  homepage "https://download.openzim.org/release/libzim/"
  url "https://github.com/openzim/libzim/archive/refs/tags/9.9.0.tar.gz"
  sha256 "f699ed98586a0e4e3d253809fc231652d90c88ea29917b2ccba33ee69f534796"
  license "GPL-2.0-or-later"
  compatibility_version 1

  bottle do
    manifest_sha256 "4801f949b6d6c4f28a475ad26ee16c5be0e2211674d0de098c23d24323bb1497"
    sha256 cellar: :any, arm64_golden_gate: "815b12cb290cadd07bf07cf4b83d8dcf7f735da0decdbbcadac9f25f633eb88a"
    sha256 cellar: :any, arm64_tahoe:       "f7ee6b43aea30e4310aeedcab9c3fc0608a4526e52c4b99e3f02f82fff97d4bd"
    sha256 cellar: :any, arm64_sequoia:     "b9b7d686a1d0c96a3cac6ba36f3188f2e6912aa3873d1d83b2998c3a83e92346"
    sha256 cellar: :any, arm64_linux:       "4148177a267d85aed18a92dce09a7e19871266494bfa621c4c98c3ff949c40f9"
    sha256 cellar: :any, x86_64_linux:      "aea5c1a73b8f52f8d7e0ebeea0a56cc6ea10edf912125a825ebf4615a8bf39ce"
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
