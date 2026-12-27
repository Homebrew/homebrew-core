class Libextractor < Formula
  desc "Library to extract meta data from files"
  homepage "https://www.gnu.org/software/libextractor/"
  url "https://ftpmirror.gnu.org/libextractor/libextractor-1.21.tar.gz"
  mirror "https://ftp.gnu.org/gnu/libextractor/libextractor-1.21.tar.gz"
  sha256 "f409b721c4116d97bc3934ffb7042ffd3d86c20197ab425d3a0de1911093722b"
  license "GPL-3.0-or-later"
  compatibility_version 1

  bottle do
    manifest_sha256 "93581a23c25f329158edcbf571ad49a0b58027fb6f5972d582cd0030f4f255c1"
    sha256 arm64_golden_gate: "cb3025b03f7df71a302b0f9274e3d146005934733823108c1e2ffe4d6e65f2e0"
    sha256 arm64_tahoe:       "7c46a162c7725bfaeeae8992d17d3672f72f82f4a7c0a89376d36276b6ec7791"
    sha256 arm64_sequoia:     "7848e8f0c64c9b2ff4beaa8ff31cfa3786ef5699eeaa46b24036a52725497268"
    sha256 arm64_linux:       "8fa77c7b447b358915a3900910c22a1f69e3c17129002ee3271788a2b0845133"
    sha256 x86_64_linux:      "0d4f9e71ac17222902dada47c3556ed57e1efe81ba0b413e7c537366cdc71d58"
  end

  depends_on "pkgconf" => :build
  depends_on "libtool"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  conflicts_with "csound", because: "both install `extract` binaries"

  deny_network_access!

  def install
    ENV.deparallelize

    system "./configure", "--disable-silent-rules", *std_configure_args
    system "make", "install"
  end

  test do
    fixture = test_fixtures("test.png")
    assert_match "Keywords for file", shell_output("#{bin}/extract #{fixture}")
  end
end
