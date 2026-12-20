class Pcre2 < Formula
  desc "Perl compatible regular expressions library with a new API"
  homepage "https://www.pcre.org/"
  url "https://github.com/PCRE2Project/pcre2/releases/download/pcre2-10.50/pcre2-10.50.tar.bz2"
  sha256 "7fab184d17d8f24f52deb4eb3782af7484541913cbc75295c5d292b1cf9e1a1d"
  license "BSD-3-Clause"
  compatibility_version 1

  livecheck do
    url :stable
    regex(/^pcre2[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "4c9a09d4b4c3b4cd9fbb559e9083bb4f8e1967d2693fe2fc52e65b461805fadf"
    sha256 cellar: :any, arm64_golden_gate: "9312e2ba8fe0fd4aeb7839d656bc3abb147839fd766ea4ab14040daee9adb40d"
    sha256 cellar: :any, arm64_tahoe:       "502f474e64361a467974dfed30cb604170c147eb13be8e046412a7a0bdb18be4"
    sha256 cellar: :any, arm64_sequoia:     "5b3afb3d71d965685599d42dbebd99fdef88dcbd21a016589bbdb1bbfec9e6d0"
    sha256 cellar: :any, arm64_linux:       "868bd5743d6797134fa9a8c198b0199059941b2d57598dafa8476f0fd57bafc0"
    sha256 cellar: :any, x86_64_linux:      "a26d1d92d5bd50f49343637b5f81468b596f83d211928cf4be99fc5c4a919f5c"
  end

  head do
    url "https://github.com/PCRE2Project/pcre2.git", branch: "main"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "libtool" => :build
  end

  uses_from_macos "bzip2"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    args = %w[
      --enable-pcre2-16
      --enable-pcre2-32
      --enable-pcre2grep-libz
      --enable-pcre2grep-libbz2
      --enable-jit
    ]

    args << "--enable-pcre2test-libedit" if OS.mac?

    system "./autogen.sh" if build.head?

    system "./configure", *args, *std_configure_args
    system "make"
    system "make", "install"
  end

  test do
    system bin/"pcre2grep", "regular expression", prefix/"README.md"
  end
end
