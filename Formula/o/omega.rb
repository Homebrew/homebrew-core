class Omega < Formula
  desc "Packaged search engine for websites, built on top of Xapian"
  homepage "https://xapian.org/"
  url "https://oligarchy.co.uk/xapian/2.2.1/xapian-omega-2.2.1.tar.xz"
  sha256 "a6206d8953183a451a337e4dcd46337a4e27e94d5b30e619b5da02df73265139"
  license "GPL-2.0-or-later"

  livecheck do
    url "https://xapian.org/download"
    regex(/href=.*?xapian-omega[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "93dc1d4ea9afdca1c98f89f926bbb356e6feacd26af867394dc653a483006b12"
    sha256 arm64_golden_gate: "19e2e2d3f7f56251ff7ecb236cc704acea8e3ef31c86cad9f233b3c8b2177db8"
    sha256 arm64_tahoe:       "58b2046b7bf255c914f288d21523a5baf12650676341438edb18632d692a2472"
    sha256 arm64_sequoia:     "8682a0a58f4b76fdb46721bf67f9eddf31a3fe0c82e48571418ce7137ebdc8af"
    sha256 arm64_linux:       "765c98a376e9f8cd88870da7e34f3cf8a1ac4599fe648f5473536e6de159ae89"
    sha256 x86_64_linux:      "46ecf567e075dd21498e409314deb87a0f49b81ef1a47dd6aebc23a12cc603d2"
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
