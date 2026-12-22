class Librist < Formula
  desc "Reliable Internet Stream Transport (RIST)"
  homepage "https://code.videolan.org/rist/"
  url "https://code.videolan.org/rist/librist/-/archive/v0.2.21/librist-v0.2.21.tar.gz"
  sha256 "5c0f9f9327c0947eedd965016f9c4987cdf96e621153c74da38d8dc40c65deb2"
  license "BSD-2-Clause"
  compatibility_version 1
  head "https://code.videolan.org/rist/librist.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "e6cdb2b8c9fecb1d3b6f2470dcc86fb96e8e4c8ba91399c3b59667650dc7c8cc"
    sha256 cellar: :any, arm64_golden_gate: "a8ca7d0149cc68244f055ac4c1dfd1c863b977c8cbdf2c7c2c80354c4999e729"
    sha256 cellar: :any, arm64_tahoe:       "71822ba19ee993fb9be48a8ad0ee6686df5228703a8eb317a7d03c6bcb6e11f4"
    sha256 cellar: :any, arm64_sequoia:     "108dce6f596f4b4bfbce1df6172e057d58d39b75ecced14403ffd97defcb65b6"
    sha256 cellar: :any, arm64_linux:       "e8a0209c9d77e0db0b58e968272c66618e60e996a229488d42e202225b267b08"
    sha256 cellar: :any, x86_64_linux:      "354ca0d1ccffeb37eb3fbd1883d479168e1e3974ed1dd7c322f4e7aad9c27ebd"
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
