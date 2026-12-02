class Omega < Formula
  desc "Packaged search engine for websites, built on top of Xapian"
  homepage "https://xapian.org/"
  url "https://oligarchy.co.uk/xapian/2.2.0/xapian-omega-2.2.0.tar.xz"
  sha256 "11f47b5a210d596eae60544db57ab79d68313b7bda584afad2a6e7d261ea35bf"
  license "GPL-2.0-or-later"

  livecheck do
    url "https://xapian.org/download"
    regex(/href=.*?xapian-omega[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "69d3cc1f65547fe087942b2da4a3668ce2778a6afa18d825c5b9d82e9d7fa85b"
    sha256 arm64_golden_gate: "6d265d12b1eca28c3949b3fe41734ab880dd8b41064f33eb1cdc9e29a7a4fe2b"
    sha256 arm64_tahoe:       "a4ed63078bf0379f83060a2084a34725539764b1051729ce67adf6dd2bb838ac"
    sha256 arm64_sequoia:     "ce52832e8e35a52a281ea8a4e8f7f8ef20014d3be5857594d9491ba7d260c793"
    sha256 arm64_linux:       "d63244d1222b015714bd5c0dd1ecb8692bba01359e79a85bb410f4185b4468de"
    sha256 x86_64_linux:      "d2c2d2fa6fd448a7b241456408dc6af1ec3cdf146ee6b0a446cb58c4314d1dfa"
  end

  depends_on "pkgconf" => :build
  depends_on "libmagic"
  depends_on "pcre2"
  depends_on "xapian"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    system "./configure", "--disable-silent-rules", *std_configure_args
    system "make", "install"
  end

  test do
    system bin/"omindex", "--db", "./test", "--url", "/", share/"doc/xapian-omega"
    assert_path_exists testpath/"./test/flintlock"
  end
end
