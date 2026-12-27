class Dropbear < Formula
  desc "Small SSH server/client for POSIX-based system"
  homepage "https://matt.ucc.asn.au/dropbear/dropbear.html"
  url "https://matt.ucc.asn.au/dropbear/releases/dropbear-2026.95.tar.bz2"
  sha256 "931b8ed5e8f5493951af656bf0e52164e7cc49a073f8942fabb580472680ad36"
  license "MIT"

  livecheck do
    url :homepage
    regex(/href=.*?dropbear[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "e5d59531956d5b02feb02d9626d664eca5e8ee0211b8785cc0dd8780bb4ac5d0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8ca8caec6c9a76f41ebb4f4247d81d90bf4372020a8fc0cbb76f3f9ca52d831d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "18a396f9a8943f9cbdebec3678e5d1c1e8efad5c2c0eb076aa7411b9703e46e8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "29aa5888fda15bf64c51d6e579a372c42d32f5127d64ea183940a7cb6cfc30e7"
    sha256 cellar: :any,                 arm64_linux:       "6d42cd4ab6de4375d9bab151c4689c3954ee32c4a3164cea074b7d7a2014d061"
    sha256 cellar: :any,                 x86_64_linux:      "482308b63781e274284b04e3ef43d49d4997f59bfaa9dbcabb3a42f7fcd9939a"
  end

  head do
    url "https://github.com/mkj/dropbear.git", branch: "main"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
  end

  uses_from_macos "libxcrypt"

  on_linux do
    depends_on "linux-pam"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    ENV.deparallelize

    if build.head?
      system "autoconf"
      system "autoheader"
    end
    system "./configure", "--prefix=#{prefix}",
                          "--enable-pam",
                          "--enable-zlib",
                          "--enable-bundled-libtom",
                          "--sysconfdir=#{etc}/dropbear"
    system "make"
    system "make", "install"
  end

  test do
    testfile = testpath/"testec521"
    system bin/"dbclient", "-h"
    system bin/"dropbearkey", "-t", "ecdsa", "-f", testfile, "-s", "521"
    assert_path_exists testfile
  end
end
