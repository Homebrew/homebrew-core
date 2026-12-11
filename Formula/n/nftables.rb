class Nftables < Formula
  include Language::Python::Virtualenv

  desc "Netfilter tables userspace tools"
  homepage "https://netfilter.org/projects/nftables/"
  url "https://www.netfilter.org/pub/nftables/nftables-1.1.7.tar.xz"
  sha256 "a6fbf060d8d4fff001517a2b94f356bb4366bfbf0ba366366f9d27cc38caa58f"
  license "GPL-2.0-or-later"
  compatibility_version 1

  livecheck do
    url "https://www.netfilter.org/projects/nftables/downloads.html"
    regex(/href=.*?nftables[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "c9f97ae87eadd785c7b31597c345bc4114b21cc1682175798398b1e473197a60"
    sha256 arm64_linux:  "f4e88eb3601de61d4bc143f045de22842b58c7768b19cc5eedb6df38769382ad"
    sha256 x86_64_linux: "5dd3c91e659a0215036dea0d2d3a28e46811f71980fff946a06deea11d89ae3c"
  end

  depends_on "pkgconf" => :build
  depends_on "python@3.15" => :build
  depends_on "gmp"
  depends_on "jansson"
  depends_on "libedit"
  depends_on "libmnl"
  depends_on "libnftnl"
  depends_on :linux
  depends_on "ncurses"
  depends_on "readline"

  deny_network_access!

  def install
    venv = virtualenv_create(libexec, python3)
    system "./configure", "--disable-silent-rules",
                          "--with-python-bin=#{venv.root}/bin/python3",
                          *std_configure_args
    system "make", "install"
  end

  test do
    assert_match "Operation not permitted (perhaps you must be root?)",
                 shell_output("#{sbin}/nft list tables 2>&1", 1)
  end
end
