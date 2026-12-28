class Gsasl < Formula
  desc "SASL library command-line interface"
  homepage "https://www.gnu.org/software/gsasl/"
  url "https://ftpmirror.gnu.org/gsasl/gsasl-2.2.5.tar.gz"
  mirror "https://ftp.gnu.org/gnu/gsasl/gsasl-2.2.5.tar.gz"
  sha256 "df945124890583b92d7d3b9703f2cfa9a7ee6c48118352a4009b5165f6216dbe"
  license "GPL-3.0-or-later"
  compatibility_version 1

  bottle do
    manifest_sha256 "05919274e986c49e8f4bdcf674449d399ee1ac538d1a80303ff5b38c7ba385d8"
    sha256 arm64_golden_gate: "73aee4b7c18588563e665bf79d3e90feec5173c7ff7dbaea75ec6efe97928a39"
    sha256 arm64_tahoe:       "1cc07cc5a0d2d4d31fabc044e76a1845b3b80e00acec1fb69ac1ecd74cf35322"
    sha256 arm64_sequoia:     "05f0de7e87442ff533a74111cc46cf838b6bc97db98fb9cf6d1032a555577b67"
    sha256 arm64_linux:       "62988eb6885e45c8d66c858e454c46bb31def18aa99b79f76a49b34d14b05a9e"
    sha256 x86_64_linux:      "d588300c42f04d655b984d634f4f0138efd687375c7336cefaad03c2cee129a4"
  end

  depends_on "libgcrypt"

  on_macos do
    depends_on "gettext"
  end

  deny_network_access!

  def install
    system "./configure", "--with-gssapi-impl=mit", *std_configure_args
    system "make", "install"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gsasl --version")
  end
end
