class LibcapNg < Formula
  desc "Library for Linux that makes using posix capabilities easy"
  homepage "https://people.redhat.com/sgrubb/libcap-ng/"
  url "https://github.com/stevegrubb/libcap-ng/archive/refs/tags/v1.0.tar.gz"
  sha256 "c6d1d1bff16023846300bf73b6b06339a1c0753a9c0557500bc3d71e7764f865"
  license all_of: ["LGPL-2.1-or-later", "GPL-2.0-or-later"]
  compatibility_version 1
  head "https://github.com/stevegrubb/libcap-ng.git", branch: "master"

  bottle do
    manifest_sha256 "3a6d6888db2aac719c30a7f365b325bac27b7c3840604869fdb421eef02b591c"
    sha256 cellar: :any, arm64_linux:  "e10514d8471feb669ae11f6d386917bece09484aa97bd80b48cb7def1be7d3c3"
    sha256 cellar: :any, x86_64_linux: "c827e43cc68a962766f87c56fe5891ad9ad7acf82cdaa06e0b2240ce0d36a8cf"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build
  depends_on "m4" => :build
  depends_on "pkgconf" => :build
  depends_on "python-setuptools" => :build
  depends_on "python@3.15" => [:build, :test]
  depends_on "swig" => :build
  depends_on :linux

  deny_network_access!

  def install
    system "./autogen.sh"
    system "./configure", "--disable-silent-rules",
                          "--with-python3",
                          *std_configure_args
    system "make", "install", "py3execdir=#{prefix}/#{Language::Python.site_packages(python3)}"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <stdio.h>
      #include <cap-ng.h>

      int main(int argc, char *argv[])
      {
        if(capng_have_permitted_capabilities() > -1)
          printf("ok");
      }
    C
    system ENV.cc, "test.c", "-I#{include}", "-L#{lib}", "-lcap-ng", "-o", "test"
    assert_equal "ok", `./test`
    system python3, "-c", "import capng"
  end
end
