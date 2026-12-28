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
    manifest_sha256 "86da7672cbe9c4c4fb29deb2e8830896210c84a4a5bc9a2412f3f595c6ceb256"
    sha256 cellar: :any, arm64_golden_gate: "44bf30bde9aeebeb8d0ff9d61236eb41b7aa881fbbf002e2b7a5d9117f51d94c"
    sha256 cellar: :any, arm64_tahoe:       "c0f6abb917c0794017c4fd56cec5c684824fda65618d5103df3e179dd387ce6b"
    sha256 cellar: :any, arm64_sequoia:     "f4427cc52bbf96a724ebc45c999b916330d7df0ef28462d3549281fc1ab367b3"
    sha256 cellar: :any, arm64_linux:       "c8d6011cf8b2137415169c578b5b568e87a49444b440bfcae607a597c8521938"
    sha256 cellar: :any, x86_64_linux:      "cf3673dbc7ed31f70735970967292d2b8970f9a6fa6df23a7bb9f19af703a17f"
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
