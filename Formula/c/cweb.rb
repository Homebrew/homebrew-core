class Cweb < Formula
  desc "Literate documentation system for C, C++, and Java"
  homepage "https://cs.stanford.edu/~knuth/cweb.html"
  url "https://github.com/ascherer/cweb/archive/refs/tags/cweb-4.12.3.tar.gz"
  sha256 "572541388e8c2d0647873bc4c6bb1019fa6382309e7234d7d4b8164c29ffea0c"
  license "Knuth-CTAN" # https://ctan.org/pkg/cweb
  compatibility_version 1

  livecheck do
    url :stable
    regex(/^cweb[._-]v?(\d+(?:\.\d+)+[a-z]?)$/i)
  end

  bottle do
    manifest_sha256 "87a8b63fa0a1e0fd33e6e18484b51f7e2d909d21abd4e05fd5f8edbfec5edfad"
    sha256 arm64_golden_gate: "44026294345f98e3becc7696663b9d863761fac142f42a3fed21ed7e04e09300"
    sha256 arm64_tahoe:       "8260328df492b5847cf2aabb3b372d22bd6f74fc4946698105e636e0f2cabb7e"
    sha256 arm64_sequoia:     "78798f94baef54f774ab760c0bd19ed76676b88d9c1e60561e9eacd085df8c85"
    sha256 arm64_linux:       "1aaae6c1bf8702e52dc6067213bfba15cce449aa09dbef87a74d8d6baf532283"
    sha256 x86_64_linux:      "21f1f386aa21e3e57ed1cadd776e62fa3b35077717963a0512209428daccdf30"
  end

  conflicts_with "texlive", because: "both install `cweb` binaries"

  deny_network_access!

  def install
    ENV.deparallelize

    macrosdir = share/"texmf/tex/generic"
    cwebinputs = lib/"cweb"

    # make install doesn't use `mkdir -p` so this is needed
    [bin, man1, macrosdir, elisp, cwebinputs].each(&:mkpath)

    system "make", "install",
      "DESTDIR=#{bin}/",
      "MANDIR=#{man1}",
      "MANEXT=1",
      "MACROSDIR=#{macrosdir}",
      "EMACSDIR=#{elisp}",
      "CWEBINPUTS=#{cwebinputs}"
  end

  test do
    (testpath/"test.w").write <<~EOS
      @* Hello World
      This is a minimal program written in CWEB.

      @c
      #include <stdio.h>
      void main() {
          printf("Hello world!");
      }
    EOS
    system bin/"ctangle", "test.w"
    system ENV.cc, "test.c", "-o", "hello"
    assert_equal "Hello world!", pipe_output("./hello")
  end
end
