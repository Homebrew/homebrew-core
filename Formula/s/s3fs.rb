class S3fs < Formula
  desc "FUSE-based file system backed by Amazon S3"
  homepage "https://github.com/s3fs-fuse/s3fs-fuse/wiki"
  url "https://github.com/s3fs-fuse/s3fs-fuse/archive/refs/tags/v1.98.tar.gz"
  sha256 "47f8f71a3622346fbaa06e6f166cd8d4caa79c7d3b9d57a64876f0d07e2a7741"
  license "GPL-2.0-or-later"
  head "https://github.com/s3fs-fuse/s3fs-fuse.git", branch: "master"

  bottle do
    manifest_sha256 "2ded4908a466473ee78dba8347081048477b0bb1c5af609605bccd497049c099"
    sha256 cellar: :any, arm64_linux:  "6fb69a6220db875d1331a058e9a096d957068203acc9b7127959033231a120bc"
    sha256 cellar: :any, x86_64_linux: "699c071e25440867af3f947a94143ce0cd9e642fb9d53b0976e75121a9005e70"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "pkgconf" => :build
  depends_on "curl"
  depends_on "libfuse"
  depends_on "libxml2"
  depends_on :linux # on macOS, requires closed-source macFUSE
  depends_on "openssl@4"

  deny_network_access!

  def install
    system "./autogen.sh"
    system "./configure", "--with-openssl", *std_configure_args
    system "make", "install"
  end

  test do
    system bin/"s3fs", "--version"
  end
end
