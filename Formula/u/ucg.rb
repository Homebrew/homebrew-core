class Ucg < Formula
  desc "Tool for searching large bodies of source code (like grep)"
  homepage "https://gvansickle.github.io/ucg/"
  license "GPL-3.0-or-later"

  stable do
    url "https://github.com/gvansickle/ucg/releases/download/0.3.3/universalcodegrep-0.3.3.tar.gz"
    sha256 "116d832bbc743c7dd469e5e7f1b20addb3b7a08df4b4441d59da3acf221caf2d"

    # Fix Xcode 9 compilation issue
    patch do
      file "Patches/ucg/xcode9.patch"
      type :backport
      resolves "https://github.com/gvansickle/ucg/issues/118"
    end

    # Backport fix for Linux
    # Ref: https://github.com/gvansickle/ucg/commit/619be108a10b49cb22441c1cbf378ea630237a2d
    patch :DATA
  end

  bottle do
    rebuild 2
    manifest_sha256 "e40564bca2009749daa455dfea01593313fb922d73dab579d3fbcb9e34101ff1"
    sha256 cellar: :any, x86_64_linux: "a314046a3e28ee32d5b4ccd3264a89ae44294e7cdc17b7813ed7805135ba1764"
  end

  head do
    url "https://github.com/gvansickle/ucg.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "libtool" => :build
  end

  depends_on "pkgconf" => :build
  depends_on arch: :x86_64 # https://github.com/gvansickle/ucg/issues/123
  depends_on "pcre2"

  on_macos do
    depends_on "argp-standalone" => :build

    # Can be undeprecated if upstream decides to support arm64 macOS
    # https://docs.brew.sh/Support-Tiers#future-macos-support
    # TODO: Make `depends_on :linux` when removing macOS support
    deprecate! date: "2025-09-25", because: :unsupported
    disable! date: "2026-09-25", because: :unsupported
  end

  deny_network_access!

  def install
    system "autoreconf", "--force", "--install", "--verbose" if build.head?
    system "./configure", "--disable-silent-rules", *std_configure_args
    system "make", "install"
  end

  test do
    (testpath/"test.txt").write("Hello World!")
    assert_match "Hello World!", shell_output("#{bin}/ucg 'Hello World' #{testpath}")
  end
end

__END__
diff --git a/src/libext/DoubleCheckedLock.hpp b/src/libext/DoubleCheckedLock.hpp
index fbce12f5d11fd384becb37fd43ce74d254fc4ac3..be06119bb8d0bb42be77bece750c40c6724606be 100644
--- a/src/libext/DoubleCheckedLock.hpp
+++ b/src/libext/DoubleCheckedLock.hpp
@@ -24,6 +24,7 @@

 #include <atomic>
 #include <functional>
+#include <mutex>

 /**
  * Function template implementing a double-checked lock.
