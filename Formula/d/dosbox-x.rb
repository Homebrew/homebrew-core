class DosboxX < Formula
  desc "DOSBox with accurate emulation and wide testing"
  homepage "https://dosbox-x.com/"
  url "https://github.com/joncampbell123/dosbox-x/archive/refs/tags/dosbox-x-v2026.12.01.tar.gz"
  sha256 "992444184a171980e7d9b729a6446bacd1ad42003f0314c18587c1fabf6007fe"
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
    manifest_sha256 "8f5fc6b5b2fddbcae4bc62aee71845e7d629cde272e111e941a1d3843fce3cce"
    sha256 arm64_golden_gate: "4595157f27990d7bb07ebe572446d0d4e5a3647e52e319aa832164f040174022"
    sha256 arm64_tahoe:       "524d22a845bd9d192f78d28ebf61b8b662d9ad7f3e2b05f4e545b5c3a11532db"
    sha256 arm64_sequoia:     "51a680aa1b62b9ad820c5578eb33a16cb73783f7c9a5ffc743a8eaff280ee60b"
    sha256 arm64_linux:       "c414c0c4e0adac34a1a580bfd3d01fa483294a9fb776a00ea4dfc0abe1acd5c9"
    sha256 x86_64_linux:      "70f2bca0b6e238779fbca26f69cce11b93b9e78d9647363d86620e2e4419c9fb"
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
