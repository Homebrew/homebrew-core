class Libdap < Formula
  desc "Framework for scientific data networking"
  homepage "https://www.opendap.org/"
  url "https://www.opendap.org/pub/source/libdap-3.21.1.tar.gz"
  sha256 "1f6c084bdbf2686121f9b2f5e767275c1e37d9ccf67c8faabc762389f95a0c38"
  license "LGPL-2.1-or-later"
  revision 1

  livecheck do
    url "https://www.opendap.org/pub/source/"
    regex(/href=.*?libdap[._-]v?(\d+(?:[.-]\d+)+)\.t/i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "6730e8018fcc802701b3a859235a708933bb4d2c2907b7d5eb32345d870a8fd8"
    sha256 arm64_golden_gate: "1a2293de71dcf84c6b1b618637e2e210f7e5c5621d3278e2f30c59a2bd6c2085"
    sha256 arm64_tahoe:       "82368534c339eb58f01941a0c293dcdad8c96697469480e96d77234a66b200e4"
    sha256 arm64_sequoia:     "f22de514c1d3d5fd17cd84630398eab528609734937a3940e1e46283167f8ed6"
    sha256 arm64_linux:       "f3f77dab00cb546f1a5dee79f3caee31ea0b3ad05adda3105f399cea5278e9fd"
    sha256 x86_64_linux:      "f15c36f8785c306d580bfa8437571db96260dbd890381c2a52c8aece087ac7b6"
  end

  head do
    url "https://github.com/OPENDAP/libdap4.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "libtool" => :build
  end

  depends_on "bison" => :build
  depends_on "pkgconf" => :build
  depends_on "libxml2"

  uses_from_macos "flex" => :build
  uses_from_macos "curl"

  on_linux do
    depends_on "util-linux" => :build # for col
    depends_on "libtirpc"
    depends_on "libuuid"
  end

  deny_network_access!

  def install
    # Work around illegal instruction in test_simple_3_error_1 on arm linux
    check_args = ["CXX=#{ENV.cxx} -fno-stack-protector"] if OS.linux? && Hardware::CPU.arm?

    system "autoreconf", "--force", "--install", "--verbose" if build.head?
    system "./configure", "--with-included-regex", *std_configure_args
    system "make"
    (buildpath/"tests/getdapTest").truncate(0) # skip getdapTest which needs network access
    system "make", "check", *check_args
    system "make", "install"
  end

  test do
    # Versions like `1.2.3-4` with a suffix appear as `1.2.3` in the output, so
    # we have to remove the suffix (if any) from the formula version to match.
    assert_match version.to_s.sub(/-\d+$/, ""), shell_output("#{bin}/dap-config --version")
  end
end
