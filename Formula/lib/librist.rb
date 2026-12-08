class Librist < Formula
  desc "Reliable Internet Stream Transport (RIST)"
  homepage "https://code.videolan.org/rist/"
  url "https://code.videolan.org/rist/librist/-/archive/v0.2.21/librist-v0.2.21.tar.gz"
  sha256 "d91bb46e22f28bbb4ba92a3c7b75f045ce4da5cebb1a4d16efa8439c09adf790"
  license "BSD-2-Clause"
  compatibility_version 1
  head "https://code.videolan.org/rist/librist.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "73ed90f901020ae5917e26826f7b2c049106211d0545d188cd8392eb5b42b0b0"
    sha256 cellar: :any, arm64_golden_gate: "e9764a02c4cbb6977dc0c4812694b463c1e627cdac5ea340d4c409cea3c40b67"
    sha256 cellar: :any, arm64_tahoe:       "841424150ad66b41cbd3dc00bc2651fd82a30059e56b58691a3dfa0df1180167"
    sha256 cellar: :any, arm64_sequoia:     "81b5dbb422327d14f6bd0d876f381a29754dc94af8af9a3c5ad058060532070a"
    sha256 cellar: :any, arm64_linux:       "722f4c9fb68efb69a615447f16cecedfde4e092be147a66e78b4398933472bdf"
    sha256 cellar: :any, x86_64_linux:      "7a0d359cda75a99010a4bbfeb68314cb4dceae9cd40f2d1dd668412bbca0f65e"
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

  patch do
    file "Patches/librist/fix-no-mbedtls-configuration.patch"
    type :unofficial
  end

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
