class Ncmpcpp < Formula
  desc "Ncurses-based client for the Music Player Daemon"
  homepage "https://rybczak.net/ncmpcpp/"
  # note, homepage did not get updated to the latest release tag in github
  url "https://github.com/ncmpcpp/ncmpcpp/archive/refs/tags/0.10.1.tar.gz"
  sha256 "ddc89da86595d272282ae8726cc7913867b9517eec6e765e66e6da860b58e2f9"
  license "GPL-2.0-or-later"
  revision 10
  head "https://github.com/ncmpcpp/ncmpcpp.git", branch: "master"

  bottle do
    manifest_sha256 "e7676ac839c7d09f288e011b5a2619c1d2b3f5e38854295b28550f72d770ee2e"
    sha256 cellar: :any, arm64_golden_gate: "3d79b73a2140f30d8decf768029b3d95389ee33358d01d8612ef2275db9ad00e"
    sha256 cellar: :any, arm64_tahoe:       "5970b8361606eb1549f0aaf8103c3005f3946ca51ca0310156ea80cf8c5bc6da"
    sha256 cellar: :any, arm64_sequoia:     "dfb2a82aa1fe9b0afc57588d90b57d5260b3f479dc59ceea4fc9699a5f26f293"
    sha256 cellar: :any, arm64_linux:       "8864c7382cf39362ed167c839c6c9143aad09655615c8be776f40430c76a6b10"
    sha256 cellar: :any, x86_64_linux:      "a3dd7c010675cafc9f5574012ea64799ebd9f8c7e681d06ed6b405db28d8b176"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build
  depends_on "pkgconf" => :build
  depends_on "boost"
  depends_on "fftw"
  depends_on "icu4c@79"
  depends_on "libmpdclient"
  depends_on "ncurses"
  depends_on "readline"
  depends_on "taglib"

  uses_from_macos "curl"

  # Backport fix for build with Boost 1.89.0
  patch do
    url "https://github.com/ncmpcpp/ncmpcpp/commit/f67d350aa9beb2abdd12c429e97ae919e5b3102c.patch?full_index=1"
    sha256 "7fa67adf722fec69793f9aa53398195294402bb09519e7bd99b388b7f99a5e59"
    type :backport
    resolves "https://github.com/ncmpcpp/ncmpcpp/pull/636",
             "https://github.com/ncmpcpp/ncmpcpp/issues/633"
  end

  # Fix build with libc++ 22
  patch do
    url "https://github.com/ncmpcpp/ncmpcpp/commit/7523f11583279a80c1578d29d6c189fa74f4aa64.patch?full_index=1"
    sha256 "684cd051e7a8a5954d2763c699482fa25b8d5b0b90e2329b02bb9dd48a1e31de"
    type :unofficial
    resolves "https://github.com/ncmpcpp/ncmpcpp/pull/665",
             "https://github.com/ncmpcpp/ncmpcpp/issues/663"
  end

  deny_network_access!

  def install
    ENV.append "LDFLAGS", "-liconv" if OS.mac?
    ENV.prepend "LDFLAGS", "-L#{formula_opt_lib("readline")}"
    ENV.prepend "CPPFLAGS", "-I#{formula_opt_include("readline")}"
    ENV.append "CXXFLAGS", "-D_XOPEN_SOURCE_EXTENDED"

    args = %w[
      --disable-silent-rules
      --enable-clock
      --enable-outputs
      --enable-visualizer
      --with-taglib
    ]

    system "autoreconf", "--force", "--install", "--verbose"
    system "./configure", *args, *std_configure_args
    system "make", "install"
  end

  test do
    ENV.delete("LC_CTYPE")
    assert_match version.to_s, shell_output("#{bin}/ncmpcpp --version")
  end
end
