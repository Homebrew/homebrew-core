class PcscLite < Formula
  desc "Middleware to access a smart card using SCard API"
  homepage "https://pcsclite.apdu.fr/"
  url "https://pcsclite.apdu.fr/files/pcsc-lite-2.5.5.tar.xz"
  sha256 "388142b5908763afacbe8fff25f50f025c30a45697e1314e0a113f2e7e6eee4d"
  license all_of: [
    "BSD-3-Clause",
    "BSD-2-Clause",     # src/auth.*
    "GPL-3.0-or-later", # src/spy/ (libpcscspy, pcsc-spy)
    "ISC",              # src/simclist.*
  ]
  revision 1
  compatibility_version 1

  livecheck do
    url "https://pcsclite.apdu.fr/files/"
    regex(/href=.*?pcsc-lite[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "6462aba45d711d3ce12ea17bffe2f5625e5a0fd2975cb7f3424a6e7ea3811e9d"
    sha256 cellar: :any, arm64_golden_gate: "df046456233ed53ff4890dec2101a18ca6d95de02c632712f9d8ffe249710627"
    sha256 cellar: :any, arm64_tahoe:       "ec9fb91a73fb82a03defe5ff68f4512419d0ef928173806723b7079559c38108"
    sha256 cellar: :any, arm64_sequoia:     "2de88b475cff744467cd1f98d8b451009535434e6aba5f8223fe2b73f16d655a"
    sha256 cellar: :any, arm64_linux:       "5402d566360974e251a58d3c88dbbdff5f96fddce2b991d3bf355d74f64526d5"
    sha256 cellar: :any, x86_64_linux:      "bf7d93aec1665325974df7387788ad05bbc4304fc6f9a47b8804f4547c49802c"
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
