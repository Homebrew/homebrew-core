class SblimSfcc < Formula
  desc "Project to enhance the manageability of GNU/Linux system"
  homepage "https://sourceforge.net/projects/sblim/"
  url "https://downloads.sourceforge.net/project/sblim/sblim-sfcc/sblim-sfcc-2.2.8.tar.bz2"
  sha256 "1b8f187583bc6c6b0a63aae0165ca37892a2a3bd4bb0682cd76b56268b42c3d6"
  license "EPL-1.0"
  revision 1

  livecheck do
    url :stable
    regex(%r{url=.*?/sblim-sfcc[._-]v?(\d+(?:\.\d+)+)\.t}i)
  end

  bottle do
    rebuild 2
    manifest_sha256 "fb79d8f2a9ef617f51748d9a182394d32f5da9158e9f09801eec1f414a5d83bc"
    sha256 cellar: :any, arm64_golden_gate: "9c0a791354fa0d99d89653bd3696c6971ab0890f58a94f0a94c68a754482a1ac"
    sha256 cellar: :any, arm64_tahoe:       "58b0cb3b14c9ec2bd55dbc48bc0e718538f28784ebe397344ce36e49ee0519f2"
    sha256 cellar: :any, arm64_sequoia:     "4a04389ce3f5f9746767d0d5b22e720febc1e9223b8358a220961c62b52bcb48"
    sha256 cellar: :any, arm64_linux:       "6b5e8fff6246e4c28fc7cbd6b6be71b31fcadc40300dd5a2c9d76f185fce3d51"
    sha256 cellar: :any, x86_64_linux:      "ba3ed40b66a55a06f1add76227eca8fd6e1149392f8028752edb1087a65ff264"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build

  uses_from_macos "curl"

  # Fix -flat_namespace being used on Big Sur and later.
  patch do
    file "Patches/libtool/configure-pre-0.4.2.418-big_sur.diff"
    type :unofficial
  end

  deny_network_access!

  def install
    if DevelopmentTools.clang_build_version >= 1500
      # Work around "backend/cimxml/grammar.c:305:9: error: call to undeclared function 'guessType'"
      # Ref: https://sourceforge.net/p/sblim/bugs/2767/
      ENV.append_to_cflags "-Wno-implicit-function-declaration"

      # Work around "ld: unknown file type in '.../cimc/libcimcclient.Versions'"
      # due to ELF symbol version files. Upstream is no longer actively maintained
      inreplace "Makefile.in", /\\\n\s*@HOST_LDFLAGS@,\$\(srcdir\)\S+\.Versions\n/, "\n"
    end

    args = []
    # Help old config scripts identify arm64 linux
    args << "--build=aarch64-unknown-linux-gnu" if OS.linux? && Hardware::CPU.arm64?

    system "./configure", *args, *std_configure_args
    system "make", "install"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <cimc/cimc.h>
      int main()
      {
        return 0;
      }
    CPP
    system ENV.cxx, "test.cpp", "-L#{lib}", "-lcimcclient", "-o", "test"
    system "./test"
  end
end
