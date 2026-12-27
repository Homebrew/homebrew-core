class Ghostscript < Formula
  desc "Interpreter for PostScript and PDF"
  homepage "https://www.ghostscript.com/"
  url "https://github.com/ArtifexSoftware/ghostpdl-downloads/releases/download/gs10081/ghostpdl-10.08.1.tar.xz"
  sha256 "907c16d16b29ffcc4932dc92ce11b4e792e1ff69ae492d7a1b4f86c46f7d6eb7"
  license "AGPL-3.0-or-later"
  compatibility_version 1

  # The GitHub tags omit delimiters (e.g. `gs9533` for version 9.53.3). The
  # `head` repository tags are formatted fine (e.g. `ghostpdl-9.53.3`) but a
  # version may be tagged before the release is available on GitHub, so we
  # check the version from the first-party website instead.
  livecheck do
    url "https://www.ghostscript.com/json/settings.json"
    strategy :json do |json|
      json["GS_VER"]
    end
  end

  no_autobump! because: :incompatible_version_format

  bottle do
    manifest_sha256 "0d6c4a4308279e75c953f32ecadb13d45e03ac4d19712648004e4ee02087600d"
    sha256 arm64_golden_gate: "29373baa35ee45df8ece92966fce9ec9080182e190042672cd11cae818e95eee"
    sha256 arm64_tahoe:       "a93c9a32e0bcc96efd98a04a668cb514f935ae372cbdc965b4d5e8f1a3016674"
    sha256 arm64_sequoia:     "64aa195ae88cb186a9a3afb5cb2c8afa56cca2115c55c6d7e2624700cca74723"
    sha256 arm64_linux:       "65169c14d6f3fd4467dd988566cfa2fa5dc1e07b305e3f43961fa15797142b90"
    sha256 x86_64_linux:      "0bb2ff864f28840a92fe6f37a15bee0f22182b73823a7f138ffc665b69629f80"
  end

  head do
    url "https://github.com/ArtifexSoftware/ghostpdl.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "libtool" => :build
  end

  depends_on "pkgconf" => :build
  depends_on "fontconfig"
  depends_on "freetype"
  depends_on "jbig2dec"
  depends_on "jpeg-turbo"
  depends_on "leptonica"
  depends_on "libarchive"
  depends_on "libidn"
  depends_on "libpng"
  depends_on "libtiff"
  depends_on "little-cms2"
  depends_on "openjpeg"
  depends_on "tesseract"

  uses_from_macos "expat"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  conflicts_with "gambit-scheme", because: "both install `gsc` binary"
  conflicts_with "gerbil-scheme", because: "both install `gsc` binary"

  # https://sourceforge.net/projects/gs-fonts/
  resource "fonts" do
    url "https://downloads.sourceforge.net/project/gs-fonts/gs-fonts/8.11%20%28base%2035%2C%20GPL%29/ghostscript-fonts-std-8.11.tar.gz"
    sha256 "0eb6f356119f2e49b2563210852e17f57f9dcc5755f350a69a46a0d641a0c401"
  end

  deny_network_access!

  def install
    # Delete local vendored sources so build uses system dependencies
    libs = %w[expat freetype jbig2dec jpeg lcms2mt leptonica libpng openjpeg tesseract tiff zlib]
    libs.each { |l| rm_r(buildpath/l) }

    configure = build.head? ? "./autogen.sh" : "./configure"

    args = %w[
      --disable-compile-inits
      --disable-cups
      --disable-gtk
      --with-system-libtiff
      --without-versioned-path
      --without-x
    ]

    # Set the correct library install names so that `brew` doesn't need to fix them up later.
    ENV["DARWIN_LDFLAGS_SO_PREFIX"] = "#{opt_lib}/"
    ENV.append_to_cflags "-fPIC" if OS.linux?
    ENV["XCFLAGS"] = ENV.cflags
    ENV["XCXXFLAGS"] = ENV.cxxflags

    # NOTE: Do not use `make install` which is for installing statically linked binaries
    # https://ghostscript.readthedocs.io/en/latest/Install.html#ghostscript-as-a-shared-object
    system configure, *args, *std_configure_args
    system "make", "so"
    ENV.deparallelize { system "make", "soinstall" }

    # Avoid conflicting with gambit-scheme by renaming gsc similar to Arch Linux, Debian and Fedora.
    # Also add symlinks so names used by statically linked binaries are available (gs, gpcl6, gxps).
    bin.install bin/"gsc" => "gs"
    bin.install_symlink "gpcl6c" => "gpcl6"
    bin.install_symlink "gxpsc" => "gxps"

    (pkgshare/"fonts").install resource("fonts")
  end

  def caveats
    <<~CAVEATS
      Ghostscript is now built `--without-versioned-path`. Temporary backwards
      compatibility symlinks exist but will be removed with 10.07.0 release.
    CAVEATS
  end

  test do
    ps = test_fixtures("test.ps")
    assert_match "Hello World!", shell_output("#{bin}/ps2ascii #{ps}")
  end
end
