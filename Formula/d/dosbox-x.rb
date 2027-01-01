class DosboxX < Formula
  desc "DOSBox with accurate emulation and wide testing"
  homepage "https://dosbox-x.com/"
  url "https://github.com/joncampbell123/dosbox-x/archive/refs/tags/dosbox-x-v2027.01.01.tar.gz"
  sha256 "8295ef9e88ef92d6bcacb90fcb8ce38ca1b1ff6385c026be7e892919d4aca05b"
  license "GPL-2.0-or-later"
  version_scheme 1
  head "https://github.com/joncampbell123/dosbox-x.git", branch: "master"

  # We check multiple releases because upstream sometimes creates releases with
  # a `dosbox-x-windows-` tag prefix and we've historically only used releases
  # with the `dosbox-x-` tag prefix. If upstream stops creating `...windows-`
  # releases in the future (or they are versions that are also appropriate for
  # the formula), we can update this to us the `GithubLatest` strategy.
  livecheck do
    url :stable
    regex(/^dosbox-x[._-]v?(\d+(?:\.\d+)+)$/i)
    strategy :github_releases
  end

  bottle do
    manifest_sha256 "f5492625e0091f340bcb2616172ecde6f6ed828b8e0d15cd66e58fdfeea30079"
    sha256 arm64_golden_gate: "d2db570a88ea77dfd3d266b19a785f0101d2fc6caa98a9165366052b757d4dbb"
    sha256 arm64_tahoe:       "180c2dad583c42d77cfaa8b17281338321d861f28a859e55a2ba60469748e31d"
    sha256 arm64_sequoia:     "b5af9d607be864217b1f18fce1ec5aa0eaf1cc4c3aa4571ef945f543710e6d95"
    sha256 arm64_linux:       "3a78ac53a1c626b25c6212d795e1e36fc54fce806d67ddfbc666a7144c71ff20"
    sha256 x86_64_linux:      "a28d870c1e22c258668c8669468427c3c482f9ae210e387f65981686bf5f906a"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "pkgconf" => :build

  depends_on "fluid-synth"
  depends_on "freetype"
  depends_on "libpng"
  depends_on "libslirp"
  depends_on "sdl2-compat"
  depends_on "sdl2_net"

  uses_from_macos "ncurses"

  on_macos do
    depends_on xcode: :build # For metal
    depends_on "gettext"
    depends_on "glib"
  end

  on_linux do
    depends_on "alsa-lib"
    depends_on "libx11"
    depends_on "libxrandr"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    # Set `LDFLAGS` to link against the Metal and QuartzCore frameworks on macOS Ventura and later
    # during ./configure to detect the Metal framework
    ENV.append "LDFLAGS", "-framework Metal -framework QuartzCore" if OS.mac? && MacOS.version >= :ventura

    args = %w[
      --enable-debug=heavy
      --enable-sdl2
      --disable-sdl2test
      --disable-sdl
      --disable-sdltest
    ]

    system "./autogen.sh"
    system "./configure", *args, *std_configure_args.reject { |s| s["--disable-debug"] }
    system "make" # Needs to be called separately from `make install`.
    system "make", "install"
  end

  test do
    assert_match "DOSBox-X version #{version}", shell_output("#{bin}/dosbox-x -version 2>&1", 1)
  end
end
