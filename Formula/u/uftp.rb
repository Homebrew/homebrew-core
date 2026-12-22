class Uftp < Formula
  desc "Secure, reliable, efficient multicast file transfer program"
  homepage "https://uftp-multicast.sourceforge.net/"
  url "https://downloads.sourceforge.net/project/uftp-multicast/source-tar/uftp-5.0.5.tar.gz"
  sha256 "0f3cd3d7f10ad230ba3335c8a10406bd25bf187abfc519720aecd6c8d5666144"
  license "GPL-3.0-or-later" => { with: "openvpn-openssl-exception" }

  livecheck do
    url :stable
    regex(%r{url=.*?/uftp[._-]v?(\d+(?:\.\d+)+)\.t}i)
  end

  bottle do
    manifest_sha256 "d26f97eff763faf2fce2f1b44f24bd062e501d0f401a0a7bb5471064b8bd047b"
    sha256 cellar: :any, arm64_golden_gate: "871c9b59fd69d0e485abebfea0ec9e57dc74d504afa183866363a4bf8e72e52f"
    sha256 cellar: :any, arm64_tahoe:       "b4ac188c7f871efbb210537e9ba44323887da2175c263844d423035b5c9b0813"
    sha256 cellar: :any, arm64_sequoia:     "bc710e4173cf1d02b404a2992b1d1c2a52c657b01a845df911bc60e567bb4438"
    sha256 cellar: :any, arm64_linux:       "02057660a47dc136fa8b3d263eb7cdab71a887a6aed95b5e47884a66b654607d"
    sha256 cellar: :any, x86_64_linux:      "24569b2fb18a34b3d92334b80a9bfd76fc07edebee1713d36a12a0f5fdec4ac4"
  end

  depends_on "openssl@4"

  deny_network_access!

  def install
    openssl_prefix = dep("openssl").opt_prefix
    system "make", "OPENSSL=#{openssl_prefix}", "DESTDIR=#{prefix}", "install"
    # the makefile installs into DESTDIR/usr/..., move everything up one and remove usr
    # the project maintainer was contacted via sourceforge on 12-Feb, he responded WONTFIX on 13-Feb
    prefix.install (prefix/"usr").children
    (prefix/"usr").unlink
  end

  service do
    run [opt_bin/"uftpd", "-d"]
    keep_alive true
    working_dir var
  end

  test do
    system bin/"uftp_keymgt"
  end
end
