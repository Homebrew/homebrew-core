class Radare2 < Formula
  desc "Reverse engineering framework"
  homepage "https://radare.org"
  license "LGPL-3.0-only"
  revision 1
  head "https://github.com/radareorg/radare2.git", branch: "master"

  stable do
    url "https://github.com/radareorg/radare2/archive/refs/tags/6.2.6.tar.gz"
    sha256 "ef5ae9a0785be28ff38ea61e3b1351232c068691868bab98613c67a8b7aa4872"

    resource "qjs" do
      url "https://github.com/quickjs-ng/quickjs/archive/b51e5278439b2fa0510fbb1f3b3dff9f0064d5d7.tar.gz"
      version "b51e5278439b2fa0510fbb1f3b3dff9f0064d5d7"
      sha256 "34e92aefe62e06638c72fe9d13e6f0c1cf445744aa0068f7fd29afba4d31fdf9"

      livecheck do
        url "https://raw.githubusercontent.com/radareorg/radare2/refs/tags/#{LATEST_VERSION}/subprojects/qjs.wrap"
        regex(/^revision = (\h+)$/i)
      end
    end

    resource "sdb" do
      url "https://github.com/radareorg/sdb/archive/refs/tags/2.6.2.tar.gz"
      sha256 "ca634db0bc0f85f1e65b05c576b791905422426df0f0a6d99cd4d0e1a40b1e8a"

      livecheck do
        url "https://raw.githubusercontent.com/radareorg/radare2/refs/tags/#{LATEST_VERSION}/subprojects/sdb.wrap"
        regex(/^revision = v?(\d+(?:\.\d+)+)$/i)
      end
    end

    # Fix build with system Zydis on Linux
    # PR ref: https://github.com/radareorg/radare2/pull/28001
    patch :DATA
  end

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "b7238287fccbe671bd215b03638d4b7d5a4cb4e9a9d3630bc5dfa494a220e6ba"
    sha256 arm64_golden_gate: "e3f4b7b657cf9ecabf02dc5cffbd0a0796704388a6b7700a13980a455984afd5"
    sha256 arm64_tahoe:       "e149fccb624dba69d92b8a4f066c54e8f1b0c4251c69c1dfd6057466b665e742"
    sha256 arm64_sequoia:     "e8679c54ef18b8b2e4126c68f9462b16bf8e1529c7a8a5313166b1594116cf8f"
    sha256 arm64_linux:       "c3a8c671b3a04798f8e1cd23262a2ec7b69aa64c3e0b325d6ab976768b982781"
    sha256 x86_64_linux:      "dc41d472942dd7492ba4d3c41c8a3d5a277d1b9268ae56cd9dc9d58d347120cf"
  end

  depends_on "capstone"
  depends_on "libmagic"
  depends_on "libzip"
  depends_on "lz4"
  depends_on "pkgconf" => :no_linkage # Required for r2pm (https://github.com/radareorg/radare2-pm/issues/170)
  depends_on "xxhash"
  depends_on "zydis"

  uses_from_macos "python" => :build

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    return unless build.head?

    # Allow HEAD to download the versions of subprojects it needs
    system "make", "-C", "subprojects", "-f", "qjs.mk"
    system "make", "-C", "subprojects", "-f", "sdb.mk"
  end

  def install
    resources.each { |r| r.stage("subprojects/#{r.name}") } if build.stable?

    system "./configure", "--prefix=#{prefix}",
                          "--with-syscapstone",
                          "--with-syslz4",
                          "--with-sysmagic",
                          "--with-sysxxhash",
                          "--with-syszip",
                          "--with-syszydis"
    system "make"
    system "make", "install"
  end

  test do
    assert_match "radare2 #{version}", shell_output("#{bin}/r2 -v")
  end
end

__END__
diff --git a/configure b/configure
index 59876f4122..dd852e9821 100755
--- a/configure
+++ b/configure
@@ -333,7 +333,7 @@ echo "EMAIL:       pancake@nopcode.org"
 echo "DESCRIPTION: The UNIX-like reverse engineering toolkit"
 echo "LANGS:       c"
 echo "REQUIRED:    libdl"
-echo "OPTIONAL:    libatomic libmagic libzydis libz libzip libxxhash libssl liblibuv>=1.0.0"
+echo "OPTIONAL:    libatomic libmagic libZydis libz libzip libxxhash libssl liblibuv>=1.0.0"
 echo "PKGCONFIG:   capstone zydis libsqsh liblz4 openssl libuv"
 echo "FLAGS:       --disable-debugger --disable-network --with-libatomic --with-sysmagic --disable-threads --disable-loadlibs --enable-threadsafety --without-qjs --without-dylink --without-fork --without-ptrace-wrap --without-gperf --without-capstone --without-zydis --with-libr --with-static-themes --with-capstone-next --with-capstone5 --with-capstone4 --with-syscapstone --without-syscapstone --with-syszydis --without-syszydis --without-sqsh --with-syslz4 --without-zip --with-syszip --with-sysxxhash --without-gpl --with-ssl --with-ssl-crypto --with-libuv --with-v35 --with-wasm-browser --with-rpath --with-bundle-prefix --with-compiler=gcc --with-ostype=auto --with-libversion=xxx --without-jemalloc --with-checks-level=2 --disable-debug-stuff"
 	exit 0
@@ -737,7 +737,7 @@ echo yes; HAVE_PKGCFG_ZYDIS=1;
 ZYDIS_LDFLAGS=$tmp; fi; fi
 check_include HAVE_ZYDIS_ZYDIS_H Zydis/Zydis.h 0
 
-check_library HAVE_LIB_ZYDIS zydis 0; fi
+check_library HAVE_LIB_ZYDIS Zydis 0; fi
 if [ 11 = "$WITH_ZYDIS$HAVE_PKGCFG_ZYDIS" ]; then
 
 USE_ZYDIS="1"
@@ -748,7 +748,7 @@ if [ 11 = "$WITH_ZYDIS$HAVE_ZYDIS_ZYDIS_H" ]; then
 if [ "$HAVE_LIB_ZYDIS" = "1" ]; then
 USE_ZYDIS="1"
 USE_SYS_ZYDIS="1"
-ZYDIS_LDFLAGS="-lzydis"
+ZYDIS_LDFLAGS="-lZydis"
 else
 USE_ZYDIS="0"
 USE_SYS_ZYDIS="0"; fi
