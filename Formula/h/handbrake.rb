class Handbrake < Formula
  desc "Open-source video transcoder available for Linux, Mac, and Windows"
  homepage "https://handbrake.fr/"
  url "https://github.com/HandBrake/HandBrake/releases/download/1.12.0/HandBrake-1.12.0-source.tar.bz2"
  sha256 "333af0e30046b5e1e1d5cdd81973f1fdb2a76a2265a85590d5cc74126369bd21"
  license "GPL-2.0-only"
  head "https://github.com/HandBrake/HandBrake.git", branch: "master"

  bottle do
    manifest_sha256 "b8ab7de3b718b45eb1866bc792f1398c74efc0ded1f7e80f6605e7d063e48874"
    sha256 cellar: :any, arm64_golden_gate: "ed4dc8514cd0999e9974c8f40f1d869d93f8c3a85565d61fecc9d4a5d2f65cbc"
    sha256 cellar: :any, arm64_tahoe:       "8ba746807270bdf9817348774205d9fe04ad2d4b49fba2ad03850a0ef5955a55"
    sha256 cellar: :any, arm64_sequoia:     "57cdbc65b184a936b49ac8d9949117b7a3eb85a0f95dd0373e4a15d520e33f65"
    sha256 cellar: :any, arm64_linux:       "5c9066fbdeca7b5f52cb8261108241ae3e4b70503040b4db29956a7a406e853e"
    sha256 cellar: :any, x86_64_linux:      "a87ce1097c470241aeafa582ea11b18a4d48e9e5a6ef27388b8ac3597e99a176"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "cmake" => :build
  depends_on "libtool" => :build
  depends_on "meson" => :build
  depends_on "nasm" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build

  depends_on "dav1d"
  depends_on "freetype"
  depends_on "fribidi"
  depends_on "harfbuzz"
  depends_on "jansson"
  depends_on "jpeg-turbo"
  depends_on "lame"
  depends_on "libass"
  depends_on "libbluray"
  depends_on "libdvdnav"
  depends_on "libdvdread"
  depends_on "libogg"
  depends_on "libvorbis"
  depends_on "libvpx"
  depends_on "opus"
  depends_on "speex"
  depends_on "svt-av1"
  depends_on "theora"
  depends_on "x264"
  depends_on "xz"
  depends_on "zimg"

  uses_from_macos "m4" => :build
  uses_from_macos "python" => :build
  uses_from_macos "bzip2"
  uses_from_macos "libxml2"

  on_macos do
    depends_on "libx11"
  end

  on_linux do
    depends_on "numactl"
    depends_on "zlib-ng-compat"
  end

  # Fetches bundled dependencies during build-time
  # TODO: try switching to Homebrew dependencies or add `fetch` method
  allow_network_access! :build

  def install
    # Several vendored dependencies, including x265 and svt-av1, attempt detection
    # of supported CPU features in the compiler via -march flags.
    ENV.runtime_cpu_detection

    # Remove bundled dependencies and use homebrew formulae
    # ffmpeg : error: use of undeclared identifier 'AV_FRAME_DATA_DOVI_RPU_BUFFER_T35'
    # x265 : error: no member named 'ambientIlluminance' in 'struct x265_param'
    libs = %w[
      freetype fribidi harfbuzz jansson lame
      libass libbluray libdav1d libdvdread libdvdnav
      libjpeg-turbo libogg libopus libspeex libtheora
      libvorbis libvpx svt-av1 x264 xz zimg
    ]
    inreplace "make/include/main.defs" do |s|
      libs.each { |dep| s.gsub! "contrib/#{dep}", "" }
    end

    inreplace "contrib/ffmpeg/module.defs", "$(FFMPEG.GCC.gcc)", "cc"

    if OS.linux? && Hardware::CPU.arm?
      # Disable SVE2 for ARM builds, as it causes issues with the x265 module.
      inreplace ["contrib/x265_10bit/module.defs", "contrib/x265_12bit/module.defs", "contrib/x265_8bit/module.defs"],
                "-DENABLE_CLI=OFF",
                "-DENABLE_CLI=OFF -DENABLE_SVE2=OFF"
    end

    ENV.append "CFLAGS", "-I#{formula_opt_include("libxml2")}/libxml2" if OS.linux?

    # NVDEC is enabled by default on Linux since 1.12.0 but needs CUDA-capable clang
    system "./configure", "--prefix=#{prefix}",
                          "--disable-xcode",
                          "--disable-gtk",
                          "--disable-nvdec"
    system "make", "-C", "build"
    system "make", "-C", "build", "install"
  end

  test do
    system bin/"HandBrakeCLI", "--help"
  end
end
