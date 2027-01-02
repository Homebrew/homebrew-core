class Ffmpeg < Formula
  desc "Play, record, convert, and stream select audio and video codecs"
  homepage "https://ffmpeg.org/"
  url "https://ffmpeg.org/releases/ffmpeg-9.1.tar.xz"
  sha256 "1a4d394ae63d190a526cd052eb4415c156b5c5e2df37efab41a7de0b8fde2433"
  # None of these parts are used by default, you have to explicitly pass `--enable-gpl`
  # to configure to activate them. In this case, FFmpeg's license changes to GPL v2+.
  # Passing `--enable-version3` changes the license to GPL v3+.
  license "GPL-3.0-or-later"
  revision 1
  compatibility_version 3
  head "https://github.com/FFmpeg/FFmpeg.git", branch: "master"

  livecheck do
    url "https://ffmpeg.org/download.html"
    regex(/href=.*?ffmpeg[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "1d4705180f87d1cf546c06f020cd2328d869cbcd9c089d525eded8c1a0a42e0e"
    sha256 arm64_golden_gate: "c1b6435415eb4c0690f8216681a355f14e23d6dc7a2dcaf3c04d20b8b2e833e8"
    sha256 arm64_tahoe:       "8e3f538a39ef822eb3e9c916bbb6765084a953eb7f2bdc21381a21de8bd3eef2"
    sha256 arm64_sequoia:     "ea595af930edd643ed39dc46f0f7bc216268dc3b21a3982405612e7f48ac6566"
    sha256 arm64_linux:       "6f68a9e17d7a4aa8e18df9724df2f38a8de692975e74016345272ee9f5b7a11c"
    sha256 x86_64_linux:      "b960dd06c8204d7ec0006a4925f3acbc89841757d52c6d908dd15435b95a54f9"
  end

  depends_on "pkgconf" => :build

  # Only add dependencies required for dependents in homebrew-core
  # or INCREDIBLY widely used and light codecs in the current year (2026).
  # Add other dependencies to ffmpeg-full formula.
  # We should expect to remove e.g. x264 eventually (>=2027) when usage of it is
  # negligible and has all moved to e.g. x265 instead.
  depends_on "dav1d"
  depends_on "lame"
  depends_on "libvmaf" # dependent: ab-av1
  depends_on "libvpx"
  depends_on "openssl@4"
  depends_on "opus"
  depends_on "sdl2-compat"
  depends_on "svt-av1"
  depends_on "x264"
  depends_on "x265"
  depends_on "xz"

  uses_from_macos "bzip2"
  uses_from_macos "libxml2"

  on_linux do
    depends_on "alsa-lib"
    depends_on "libx11"
    depends_on "libxcb"
    depends_on "libxext"
    depends_on "libxv"
    depends_on "zlib-ng-compat"
  end

  on_intel do
    depends_on "nasm" => :build
  end

  deny_network_access!

  def install
    # The new linker leads to duplicate symbol issue https://github.com/homebrew-ffmpeg/homebrew-ffmpeg/issues/140
    ENV.append "LDFLAGS", "-Wl,-ld_classic" if DevelopmentTools.ld64_version.between?("1015.7", "1022.1")

    # Fine adding any new options that don't add dependencies to the formula.
    args = %W[
      --prefix=#{prefix}
      --enable-shared
      --enable-pthreads
      --enable-version3
      --cc=#{ENV.cc}
      --host-cflags=#{ENV.cflags}
      --host-ldflags=#{ENV.ldflags}
      --enable-ffplay
      --enable-gpl
      --enable-libsvtav1
      --enable-libopus
      --enable-libx264
      --enable-libmp3lame
      --enable-libdav1d
      --enable-libvmaf
      --enable-libvpx
      --enable-libx265
      --enable-openssl
    ]
    # Avoid opportunistic Vulkan support from headers installed for other formulae
    args << "--disable-vulkan"

    if OS.mac?
      # Needs corefoundation, coremedia, corevideo
      args += %w[--enable-videotoolbox --enable-audiotoolbox]
      # Avoid opportunistic linkage to X11 libraries installed for other formulae
      args += %w[--disable-libxcb --disable-xlib]
    end
    args << "--enable-neon" if Hardware::CPU.arm?

    system "./configure", *args
    system "make", "install"

    # Build and install additional FFmpeg tools
    system "make", "alltools"

    media_scripts = %w[dvd2concat loudnorm.rb make_chlayout_test normalize.py plotframes zmqshell.py]
    bin.install media_scripts.map { |name| "tools/#{name}" }

    # The remaining scripts are for FFmpeg development.
    tools = (buildpath/"tools").children.select { |f| f.file? && f.executable? }
    scripts, binaries = tools.partition { |f| f.binread(2) == "#!" }
    bin.install binaries
    (libexec/"tools").install scripts
    pkgshare.install buildpath/"tools/python"
  end

  def caveats
    <<~EOS
      ffmpeg-full includes additional tools and libraries that are not included in the regular ffmpeg formula.
    EOS
  end

  test do
    # Create a 5 second test MP4
    mp4out = testpath/"video.mp4"
    system bin/"ffmpeg", "-filter_complex", "testsrc=rate=1:duration=5", mp4out
    assert_path_exists mp4out, "Failed to create video.mp4!"
  end
end
