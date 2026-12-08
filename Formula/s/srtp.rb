class Srtp < Formula
  desc "Implementation of the Secure Real-time Transport Protocol"
  homepage "https://github.com/cisco/libsrtp"
  url "https://github.com/cisco/libsrtp/archive/refs/tags/v2.8.3.tar.gz"
  sha256 "dd658603493bfca0c66acee174c9655083a267f56f69d92a9d931300eb21b059"
  license "BSD-3-Clause"
  compatibility_version 1
  head "https://github.com/cisco/libsrtp.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "dd3121194f47f229eb96332572e82dda38b5f709b1154b3ae1fc30ce84280cce"
    sha256 cellar: :any, arm64_golden_gate: "e22894a51b3ed36bd4a6c2b624f36475c5e6d1832a65f3e86e246f02a6492f09"
    sha256 cellar: :any, arm64_tahoe:       "449cae6c909bc8e91a4ea0fadd3aaf3789ce6646bbb58c4e0b27e17d04dce10e"
    sha256 cellar: :any, arm64_sequoia:     "118bf2178789ef50a6d362b66cb5121ace1bb91cea8f76da5732ee0ac8644ad7"
    sha256 cellar: :any, arm64_linux:       "21947753ea0efc49cb7086f6cb3ffb9b488dfb52024808379ae85fafafe783df"
    sha256 cellar: :any, x86_64_linux:      "96960986d489cc37063eda6488208bb6adf7814703967ba40436349c8638fa0a"
  end

  depends_on "pkgconf" => :build
  depends_on "openssl@4"

  deny_network_access!

  def install
    system "./configure", "--enable-openssl", *std_configure_args
    system "make", "test"
    system "make", "shared_library"
    system "make", "install" # Can't go in parallel of building the dylib
    libexec.install "test/rtpw"
  end

  test do
    system libexec/"rtpw", "-l"
  end
end
