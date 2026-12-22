class Btparse < Formula
  desc "BibTeX utility libraries"
  homepage "https://metacpan.org/dist/Text-BibTeX/view/btparse/doc/btparse.pod"
  url "https://cpan.metacpan.org/authors/id/A/AM/AMBS/btparse/btparse-0.35.tar.gz"
  sha256 "631bf1b79dfd4c83377b416a12c349fe88ee37448dc82e41424b2f364a99477b"
  license "GPL-2.0-or-later"

  bottle do
    rebuild 1
    manifest_sha256 "b23bceeeb2d7aca4205f4a3d11a67773f80dff73bbe35d7e3339874610ad0339"
    sha256 cellar: :any, arm64_golden_gate: "ed21f5ae41ae731b7b09fcbd41ec3de1753a90683ab114fac541241c2ea15da5"
    sha256 cellar: :any, arm64_tahoe:       "3328727c6845d552da87a1fc1d5f7c42e16a978608b1542552ea049fafc07199"
    sha256 cellar: :any, arm64_sequoia:     "51bd5fa978cdd2fdd63f089269d1a93c66d1284f63fb7a77312f0781b71ee916"
    sha256 cellar: :any, arm64_linux:       "d46aa89ce25760501096ccf1886c963fdd139690cabab44d97b72f6e08838f92"
    sha256 cellar: :any, x86_64_linux:      "aef217eda2c7eb689d37f0fa5f3b8458fbcbc3451486d23df985deca02281c85"
  end

  deny_network_access!

  def install
    # workaround for Xcode 14.3
    if DevelopmentTools.clang_build_version >= 1403 || (OS.linux? && Hardware::CPU.arm?)
      ENV.append "CFLAGS", "-Wno-implicit-function-declaration"
    end

    # Fix flat namespace usage
    inreplace "configure", "${wl}-flat_namespace ${wl}-undefined ${wl}suppress", "${wl}-undefined ${wl}dynamic_lookup"

    args = []
    # Help old config scripts identify arm64 linux
    args << "--build=aarch64-unknown-linux-gnu" if OS.linux? && Hardware::CPU.arm64?

    system "./configure", "--mandir=#{man}", *args, *std_configure_args
    system "make", "install"
  end

  test do
    (testpath/"test.bib").write <<~BIBTEX
      @article{mxcl09,
        title={{H}omebrew},
        author={{H}owell, {M}ax},
        journal={GitHub},
        volume={1},
        page={42},
        year={2009}
      }
    BIBTEX

    system bin/"bibparse", "-check", "test.bib"
  end
end
