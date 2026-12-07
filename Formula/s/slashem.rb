require "etc"

class Slashem < Formula
  desc "Fork/variant of Nethack"
  homepage "https://slashem.sourceforge.net/"
  url "https://downloads.sourceforge.net/project/slashem/slashem-source/0.0.8E0F1/se008e0f1.tar.gz"
  version "0.0.8E0F1"
  sha256 "e9bd3672c866acc5a0d75e245c190c689956319f192cb5d23ea924dd77e426c3"
  license "NGPL"

  livecheck do
    url :stable
    regex(%r{url=.*?/slashem-source/([^/]+)/[^.]+\.t}i)
  end

  no_autobump! because: :incompatible_version_format

  bottle do
    rebuild 1
    manifest_sha256 "4f9d6839212ff3ffb7cc7b85563febe55346654515563bcb3d4014500e4d9bc4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4ba3f7b9627a3d9aafa3fce84107c5cd80de8cd97ab34ca341ae474bfb0fcd96"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c68b152e6d62ff2cf69be5862aeaa1ebf4d960cdc398588249f3f2dd10afcf7a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8c565b891f3c456b357074f3349e9643f03795b4e50e466270f0323742c5f300"
    sha256 cellar: :any,                 arm64_linux:       "91c5b9cd2f1872a3986bf3e61e5caa71982803f55d9574f6217fb20fc66146c6"
    sha256 cellar: :any,                 x86_64_linux:      "68234dd53821fcee5dab25b447279d09d70ef88e5f0baa51d16336fc64371580"
  end

  depends_on "pkgconf" => :build

  uses_from_macos "bison" => :build
  uses_from_macos "flex" => :build
  uses_from_macos "ncurses"

  skip_clean "slashemdir/save"

  # Fixes compilation error in OS X: https://sourceforge.net/p/slashem/bugs/896/
  patch :DATA

  # https://sourceforge.net/p/slashem/bugs/964/ for C99 compatibility
  patch do
    url "https://sourceforge.net/p/slashem/bugs/964/attachment/slashem-c99.patch"
    sha256 "ef21a6e3c64a5cf5cfe83305df7611aa024384ae52ef6be4242b86d3d38da200"
    type :unofficial
    resolves "https://sourceforge.net/p/slashem/bugs/964/"
  end

  # Fixes user check on older versions of OS X: https://sourceforge.net/p/slashem/bugs/895/
  # Fixed upstream: https://slashem.cvs.sourceforge.net/viewvc/slashem/slashem/configure?r1=1.13&r2=1.14&view=patch
  patch :p0 do
    url "https://gist.githubusercontent.com/mistydemeo/76dd291c77a509216418/raw/65a41804b7d7e1ae6ab6030bde88f7d969c955c3/slashem-configure.patch"
    sha256 "c91ac045f942d2ee1ac6af381f91327e03ee0650a547bbe913a3bf35fbd18665"
    type :backport
    resolves "https://sourceforge.net/p/slashem/bugs/895/"
  end

  deny_network_access!

  def install
    ENV.deparallelize
    # Fix issue where ioctl is not declared and fails on Sonoma
    inreplace "sys/share/ioctl.c", "#include \"hack.h\"", "#include \"hack.h\"\n#include <sys/ioctl.h>"

    args = %W[
      --with-mandir=#{man}
      --with-group=#{Etc.getpwuid.gid}
      --with-owner=#{Etc.getpwuid.name}
      --enable-wizmode=#{Etc.getpwuid.name}
    ]
    # Help old config scripts identify arm64 linux
    args << "--build=aarch64-unknown-linux-gnu" if OS.linux? && Hardware::CPU.arm64?

    system "./configure", *args, *std_configure_args
    system "make", "install"

    man6.install "doc/slashem.6", "doc/recover.6"
  end

  test do
    cp_r "#{prefix}/slashemdir", testpath/"slashemdir"

    require "expect"
    require "pty"
    ENV["TERM"] = "xterm"
    PTY.spawn(prefix/"slashemdir/slashem", "-d", testpath/"slashemdir") do |r, w, pid|
      r.expect "Shall"
      w.write "q"
      Process.wait pid
    end
  end
end

__END__
diff --git a/win/tty/termcap.c b/win/tty/termcap.c
index c3bdf26..8d00b11 100644
--- a/win/tty/termcap.c
+++ b/win/tty/termcap.c
@@ -960,7 +960,7 @@ cl_eos()			/* free after Robert Viduya */

 #include <curses.h>

-#if !defined(LINUX) && !defined(__FreeBSD__)
+#if !defined(LINUX) && !defined(__FreeBSD__) && !defined(__APPLE__)
 extern char *tparm();
 #endif
