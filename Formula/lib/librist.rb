class Librist < Formula
  desc "Reliable Internet Stream Transport (RIST)"
  homepage "https://code.videolan.org/rist/"
  url "https://code.videolan.org/rist/librist/-/archive/v0.2.22/librist-v0.2.22.tar.gz"
  sha256 "cae76ae67a9974d172f0ec98f3f17f01fcf57e3c95f483eae6b5e95b8530d130"
  license "BSD-2-Clause"
  compatibility_version 1
  head "https://code.videolan.org/rist/librist.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "a7e802e72d53b72fc53ee853ca597f39fd26e37a8464833e72570126da990b31"
    sha256 cellar: :any, arm64_golden_gate: "f5a5bdb3340d9454dc2738cf36d63ac8985a5ab7cdd56b7000b737af70786bbb"
    sha256 cellar: :any, arm64_tahoe:       "3a3ccdbaa496f21d35fd6be15fda5af5e86c459a247ca5ea7768974598f5ec03"
    sha256 cellar: :any, arm64_sequoia:     "cb0853856853e263a8cfc6f9e5b0325ca247c57ff52d9613a069a90a17e48659"
    sha256 cellar: :any, arm64_linux:       "eba385b3b6a87f8b8b9e43931a7b5928bd43f41f9d260ee2e97e3502be008351"
    sha256 cellar: :any, x86_64_linux:      "5ad042308d206d6420b1667dcb00bf7cfb9e4cf318de2b96559d829a24ac5d84"
  end

  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build
  depends_on "cjson"
  depends_on "gmp"
  depends_on "gnutls"
  depends_on "libmicrohttpd"
  depends_on "lz4"
  depends_on "nettle"

  deny_network_access!

  def install
    ENV.append "LDFLAGS", "-Wl,-rpath,#{rpath}"

    # Use gnutls as it is already a dependency via libmicrohttpd.
    # Also aligns with Debian and Fedora.
    args = %w[
      --default-library=both
      -Dfallback_builtin=false
      -Duse_nettle=true
      -Duse_mbedtls=false
    ]

    system "meson", "setup", "build", *args, *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
  end

  test do
    assert_match "Starting ristsender", shell_output("#{bin}/ristsender 2>&1", 1)
  end
end
