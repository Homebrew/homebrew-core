class Nghttp2 < Formula
  desc "HTTP/2 C Library"
  homepage "https://nghttp2.org/"
  url "https://github.com/nghttp2/nghttp2/releases/download/v1.72.0/nghttp2-1.72.0.tar.gz"
  sha256 "443b05d6cae9ffe934257d350c6fb93a68d0a082503f09030a08f4b32d798dcd"
  license "MIT"

  bottle do
    manifest_sha256 "e633dc9bceb509af21ba61a7ce88856f6a1eba522999aa30da12f74714132596"
    sha256 cellar: :any, arm64_golden_gate: "e9e7e9d6625472bc87c499f07b75ace5e9427705dff6b343849b9ba73e068736"
    sha256 cellar: :any, arm64_tahoe:       "5290cd200b030e5c273eb23db41e15b6c560db2fd7cc617af2d89ab3c4007d69"
    sha256 cellar: :any, arm64_sequoia:     "9bf3f28707c086bd3aefdac453bae33e9fa18dae717522a5c978a8e2a6f5e131"
    sha256 cellar: :any, arm64_linux:       "862909f088ff37537cd8efd549e535984166d44d4c775624a8afa9073e4b2dab"
    sha256 cellar: :any, x86_64_linux:      "4c90afe78095e33224b3f1ec8bf62f88997eef6d14ee06a3b35aa60d88070cad"
  end

  head do
    url "https://github.com/nghttp2/nghttp2.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "libtool" => :build
  end

  depends_on "pkgconf" => :build
  depends_on "c-ares"
  depends_on "jemalloc"
  depends_on "libev"
  depends_on "libnghttp2"
  depends_on "openssl@4"

  uses_from_macos "libxml2"

  on_macos do
    depends_on "llvm" => :build if DevelopmentTools.clang_build_version <= 1500
  end

  on_linux do
    depends_on "zlib-ng-compat"
  end

  fails_with :clang do
    build 1500
    cause "Requires C++23 <print> header"
  end

  fails_with :gcc do
    version "13"
    cause "Requires C++23 <print> header"
  end

  allow_network_access! :test

  def install
    # Don't build nghttp2 library - use the previously built one.
    inreplace "Makefile.in", /(SUBDIRS =) lib/, "\\1"
    inreplace Dir["**/Makefile.in"] do |s|
      # These don't exist in all files, hence audit_result being false.
      s.gsub!(%r{^(LDADD = )\$[({]top_builddir[)}]/lib/libnghttp2\.la}, "\\1-lnghttp2", audit_result: false)
      s.gsub!(%r{\$[({]top_builddir[)}]/lib/libnghttp2\.la}, "", audit_result: false)
    end

    args = %w[
      --disable-silent-rules
      --enable-app
      --disable-examples
      --disable-hpack-tools
      --disable-python-bindings
      --without-systemd
    ]

    system "autoreconf", "--force", "--install", "--verbose" if build.head?
    system "./configure", *args, *std_configure_args
    system "make"
    system "make", "install"
  end

  test do
    system bin/"nghttp", "-nv", "https://nghttp2.org"
    refute_path_exists lib
  end
end
