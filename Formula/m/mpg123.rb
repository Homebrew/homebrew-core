class Mpg123 < Formula
  desc "MP3 player for Linux and UNIX"
  homepage "https://www.mpg123.de/"
  url "https://www.mpg123.de/download/mpg123-1.34.1.tar.bz2"
  mirror "https://downloads.sourceforge.net/project/mpg123/mpg123/1.34.1/mpg123-1.34.1.tar.bz2"
  sha256 "e96ff1978a60511fa2e23c06bcd056d81f57e2a11de7d3dcbbaca71975fcb0ad"
  license "LGPL-2.1-only"
  revision 1
  compatibility_version 1

  livecheck do
    url "https://www.mpg123.de/download/"
    regex(/href=.*?mpg123[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "d717b868a6aeba3324e677d19987b541e9f0cd2881aed8fa19b03489ddd333b6"
    sha256 arm64_golden_gate: "1c6d610706d9fb9f196df992354ca8ac428293a79ce46c4e0f57d983735bf899"
    sha256 arm64_tahoe:       "9f7ef75d41b996af35a01cc5ad83132a4625331d7719531701c8853e82eb5381"
    sha256 arm64_sequoia:     "1321f639d916fffc2475b9f08eaf8b40676032677c23e284e691de6a7fc3fd17"
    sha256 arm64_linux:       "a20baa2e52f56a4aa591999957ca2b06c7b56a1b233cc7e849a29985f56fd0a8"
    sha256 x86_64_linux:      "92eccd6444578f8feb90ffa5c62e601045a601a7cb2287712bb6101f6399e2a6"
  end

  # Skip the thread-unsafe SIGILL NEON probe when the compiler already targets NEON (all Homebrew ARM builds).
  # Fixed upstream in svn r5639 and r5640, due in 1.33.8; remove this patch with that release.
  # Upstream bug: https://sourceforge.net/p/mpg123/bugs/394/
  patch :DATA

  deny_network_access!

  def install
    args = %w[
      --with-module-suffix=.so
      --enable-static
    ]

    args << "--with-default-audio=coreaudio" if OS.mac?

    args << if Hardware::CPU.arm?
      "--with-cpu=aarch64"
    else
      "--with-cpu=x86-64"
    end

    system "./configure", *args, *std_configure_args
    system "make", "install"
  end

  test do
    system bin/"mpg123", "--test", test_fixtures("test.mp3")
    assert_match "generic_dither", shell_output("#{bin}/mpg123 --list-cpu")
  end
end

__END__
--- a/src/libmpg123/getcpuflags_arm.c
+++ b/src/libmpg123/getcpuflags_arm.c
@@ -36,7 +36,10 @@
 
 unsigned int INT123_getcpuflags(struct cpuflags* cf)
 {
-#ifndef _M_ARM
+#if defined(__ARM_NEON)
+	// The compiler may emit NEON anywhere, so it must be present. The SIGILL probe below is not thread-safe.
+	cf->has_neon = 1;
+#elif !defined(_M_ARM)
 	struct sigaction act, act_old;
 	act.sa_handler = mpg123_arm_catch_sigill;
 	act.sa_flags = SA_RESTART;
