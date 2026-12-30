class PcscLite < Formula
  desc "Middleware to access a smart card using SCard API"
  homepage "https://pcsclite.apdu.fr/"
  url "https://pcsclite.apdu.fr/files/pcsc-lite-2.5.6.tar.xz"
  sha256 "4ad7f7a59008f3fc1b9aa13e258794835c0b0f24427e33a93d02b45e4f76a71a"
  license all_of: [
    "BSD-3-Clause",
    "BSD-2-Clause",     # src/auth.*
    "GPL-3.0-or-later", # src/spy/ (libpcscspy, pcsc-spy)
    "ISC",              # src/simclist.*
  ]
  compatibility_version 1

  livecheck do
    url "https://pcsclite.apdu.fr/files/"
    regex(/href=.*?pcsc-lite[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "ae8b90d780863e1c9e6dd16020917863db8c0dbfe517a18acf0379c1a0e98c82"
    sha256               arm64_golden_gate: "b26ef1ad350bd1d0a3b71d86a3bce6695f9c618e400e55da69c525eb931b3d90"
    sha256               arm64_tahoe:       "6b3a0cd881026ac3c4c78eb7d78d4eadc613b42b439c8defaa28dee0dd0c8425"
    sha256               arm64_sequoia:     "581022a16ff9f5b019533a88a9cf7399319183738daecc4180613f9ef408ab60"
    sha256 cellar: :any, arm64_linux:       "3ae18fa488d9584d3f0a584d16b77c5e573a211951f9f963b32a3cc8c9ea65f5"
    sha256 cellar: :any, x86_64_linux:      "59bfcf209b88508e169927c68c79486cae8f17041286e27d6776dab7060d406b"
  end

  keg_only :shadowed_by_macos, "macOS provides PCSC.framework"

  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build

  uses_from_macos "flex" => :build

  deny_network_access!

  def install
    args = %W[
      -Dlibsystemd=false
      -Dlibudev=false
      -Dpolkit=false
      -Dsysconfdir=#{etc}
      -Dsbindir=#{sbin}
    ]
    # On Linux, keep the upstream default to connect to the system pcscd.
    args << "-Dipcdir=#{var}/run" if OS.mac?

    system "meson", "setup", "build", *args, *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
  end

  test do
    system sbin/"pcscd", "--version"
  end
end
