class Lcdproc < Formula
  desc "Display real-time system information on a LCD"
  homepage "https://www.lcdproc.org/"
  url "https://github.com/lcdproc/lcdproc/releases/download/v0.5.9/lcdproc-0.5.9.tar.gz"
  sha256 "d48a915496c96ff775b377d2222de3150ae5172bfb84a6ec9f9ceab962f97b83"
  license "GPL-2.0-or-later"
  revision 2

  bottle do
    rebuild 1
    manifest_sha256 "60ca7d2beaff947d79088716d3c81b9216a1f4137e1ffa666360e9ca2ccc8948"
    sha256 arm64_golden_gate: "aa16895b09d35904342e76d15cec36e14e4fb9c0510542be100e99667914e9ee"
    sha256 arm64_tahoe:       "563095644cbbb33a46a52610297bd488429b18a9423396a1e8125d8f7eb418fb"
    sha256 arm64_sequoia:     "6ae01e800dadb8511dc6657fc6ba15d129ecf4633db724ab4c6462fa0d84494f"
    sha256 arm64_linux:       "c48c23de1c23ddd7ca478ea63cfd561323187fcb930fd5b3838259797733f193"
    sha256 x86_64_linux:      "856b842d40302524671372b1448e902bdde5c559e83f2ac726ad7462bf6c2255"
  end

  depends_on "pkgconf" => :build

  depends_on "libftdi"
  depends_on "libusb"
  depends_on "libusb-compat" # Remove when all drivers migrated https://github.com/lcdproc/lcdproc/issues/13

  uses_from_macos "ncurses"

  # Backport support for non-x86_64 platforms from
  # https://github.com/lcdproc/lcdproc/commit/695aa0f76173a03295a6d897d7260a09951931bc
  patch :DATA

  deny_network_access!

  def install
    ENV.append_to_cflags "-fcommon" if ENV.compiler.to_s.start_with?("gcc")

    system "./configure", "--disable-silent-rules",
                          "--enable-drivers=all",
                          "--enable-libftdi=yes",
                          *std_configure_args
    system "make", "install"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/lcdproc -v 2>&1")
  end
end

__END__
diff --git a/server/drivers/port.h b/server/drivers/port.h
index c584cd4e774c3e081f8b84017acaa7330837421b..f80a09d79c15c46cb8c93d0710038643c5b0ea6a 100644
--- a/server/drivers/port.h
+++ b/server/drivers/port.h
@@ -94,7 +94,7 @@ static inline int port_deny_multiple(unsigned short port, unsigned short count);
 /*  ---------------------------- Linux ------------------------------------ */
 /*  Use ioperm, inb and outb in <sys/io.h> (Linux) */
 /*  And iopl for higher addresses of PCI LPT cards */
-#if defined HAVE_IOPERM
+#if defined HAVE_IOPERM && (defined(__x86__) || defined(__x86_64__))
 
 /* Glibc2 and Glibc1 */
 # ifdef HAVE_SYS_IO_H
@@ -333,7 +333,7 @@ static inline int port_deny_multiple (unsigned short port, unsigned short count)
 	return i386_set_ioperm(port, count, 0);
 }
 
-#else
+#elif (defined(__x86__) || defined(__x86_64__))
 
 /*  ------------------------- Everything else ----------------------------- */
 /*  Last chance! Use /dev/io and i386 ASM code (BSD4.3 ?) */
@@ -384,6 +384,10 @@ static inline int port_deny_multiple (unsigned short port, unsigned short count)
 	return 0;
 }
 
+#else
+
+#error No low level lpt port access supported on this platform.
+
 #endif
 
 #endif /* PORT_H */
diff --git a/server/drivers/serialVFD_io.c b/server/drivers/serialVFD_io.c
index 8dbc3794889ec080e3053d457b10ac451a48dd9c..e20c0ea5ee1a03c970e6e2123718fc8f1f8d59bc 100644
--- a/server/drivers/serialVFD_io.c
+++ b/server/drivers/serialVFD_io.c
@@ -41,8 +41,14 @@
 
 #include "lcd.h"
 #include "shared/report.h"
+
+#ifdef HAVE_PCSTYLE_LPT_CONTROL
+
 #include "lpt-port.h"
 #include "port.h"
+
+#endif
+
 #include "serialVFD_io.h"
 #include "serialVFD.h"
 
