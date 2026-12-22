class Nvi < Formula
  desc "44BSD re-implementation of vi"
  homepage "https://repo.or.cz/nvi.git"
  url "https://deb.debian.org/debian/pool/main/n/nvi/nvi_1.81.6.orig.tar.gz"
  sha256 "8bc348889159a34cf268f80720b26f459dbd723b5616107d36739d007e4c978d"
  license "BSD-3-Clause"
  revision 6

  livecheck do
    url "https://deb.debian.org/debian/pool/main/n/nvi/"
    regex(/href=.*?nvi[._-]v?(\d+(?:\.\d+)+)\.orig\.t/i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "2bc28bd15b813a1472f4992e580b0314e77b28012dbbd61f58820dfc1e50739b"
    sha256 cellar: :any, arm64_golden_gate: "a8016883af00a8026ce3fc209d45518139ad890f0f4d2ce4d52c199838160552"
    sha256 cellar: :any, arm64_tahoe:       "13252de9061e54ba80fb54a1787c01bbf3cdd42fe0abab2f73cdcd730a972968"
    sha256 cellar: :any, arm64_sequoia:     "9668a362e3eba4b9f51ef7bd3523e9ba35cb458fc5ce08a99831f3a2189c85fc"
    sha256 cellar: :any, arm64_linux:       "ce3c0b59c3e590c2339274a4f8eacfd63a376ff3b4f9d241f43bc90887a76130"
    sha256 cellar: :any, x86_64_linux:      "9c3072e152a7bae6047ffa824e8b0fd4cd8c1b4150a493e96d899b42553ce8f1"
  end

  # Last release in 2007 and build requires many patches from MacPorts and Debian.
  # Also, nvi has been removed from Alpine, Fedora, FreeBSD Ports and Gentoo
  # See: https://repology.org/project/nvi/history
  deprecate! date: "2026-05-21", because: :unmaintained
  disable! date: "2027-05-21", because: :unmaintained

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build
  depends_on "xz" => :build # Homebrew bug. Shouldn't need declaring explicitly.
  depends_on "berkeley-db@5"

  uses_from_macos "ncurses"

  # Patches per MacPorts
  # The first corrects usage of BDB flags.
  patch :p0 do
    file "Patches/nvi/patch-common__db.h"
  end

  patch :p0 do
    file "Patches/nvi/patch-dist__port.h.in"
  end

  patch :p0 do
    file "Patches/nvi/patch-ex_script.c.diff"
  end

  patch :p0 do
    url "https://raw.githubusercontent.com/macports/macports-ports/a0cae35e9fce0f3d591af204ff72aa0a98606d05/editors/nvi/files/patch-common_key.h.diff"
    sha256 "3f923f33b98c90a5f96b7e8853d753871abcf93acd75052964ade2d9574502c5"
    type :unofficial
  end

  # Upstream have been pretty inactive for a while, so we may want to kill this
  # formula at some point unless that changes. We're leaning hard on Debian now.
  patch do
    url "https://deb.debian.org/debian/pool/main/n/nvi/nvi_1.81.6-17.debian.tar.xz"
    sha256 "4f81fa274e71093d212ca981dc510e9bf2f1d4716f3c447ec2402607aa394bca"
    type :backport
    # 31regex_heap_overflow.patch fixes the Henry Spencer regex overflow, see https://bugs.debian.org/778412
    resolves "CVE-2015-2305"
    apply "patches/03db4.patch",
          "patches/19include_term_h.patch",
          "patches/20glibc_has_grantpt.patch",
          "patches/24fallback_to_dumb_term.patch",
          "patches/26trailing_tab_segv.patch",
          "patches/27support_C_locale.patch",
          "patches/31regex_heap_overflow.patch"
  end

  deny_network_access!

  def install
    # autoconf 2.73 selects C23, which rejects nvi's K&R definitions and `()` prototypes
    ENV["ac_cv_prog_cc_c23"] = "no"

    cd "dist" do
      # Run autoreconf on macOS to rebuild configure script so that it doesn't try
      # to build with a flat namespace.

      # These files must be present for autoreconf to work.
      %w[AUTHORS ChangeLog NEWS README].each { |f| touch f }
      system "autoreconf", "--force", "--install", "--verbose"

      # Xcode 12 needs the "-Wno-implicit-function-declaration" to compile successfully
      # The usual trick of setting $CFLAGS in the environment doesn't work for this
      # configure file though, but specifying an explicit CC setting does
      system "./configure", "--program-prefix=n",
                            "CC=" + ENV.cc + " -Wno-implicit-function-declaration -Wno-incompatible-pointer-types",
                            *std_configure_args
      system "make"
      ENV.deparallelize
      system "make", "install"
    end
  end

  test do
    (testpath/"test").write("This is toto!\n")
    pipe_output("#{bin}/nvi -e test", "%s/toto/tutu/g\nwq\n")
    assert_equal "This is tutu!\n", File.read("test")
  end
end
