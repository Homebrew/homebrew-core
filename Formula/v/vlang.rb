class Vlang < Formula
  desc "V programming language"
  homepage "https://vlang.io"
  # NOTE: Keep this in sync with V compiler below when updating
  url "https://github.com/vlang/v/archive/refs/tags/0.5.3.tar.gz"
  sha256 "16e8d42bc560657c90729b2cc88f403a5d0361ad8c217343261c8f900953c02a"
  license "MIT"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "484d17615c10fadb74429a1e33a5744777a1be205f1d0e95cc8550037a88fb7f"
    sha256 cellar: :any, arm64_golden_gate: "fe52cc5cc9664125cdc27f79b5cf11498ac216d69a79fccff398a317c208b12c"
    sha256 cellar: :any, arm64_tahoe:       "4eec1cfb8e860a6c5cb994435c739ed861809adec3cc63073747abbff808ac56"
    sha256 cellar: :any, arm64_sequoia:     "ab823ca250ab6d74a6ae66e33f4db93dfd35e51ce01623d06e2f7433b208011c"
    sha256 cellar: :any, arm64_linux:       "f4cd68813e176b6868d78f6df6bd4fd998b87e98f6e4f22c678ecfb1f831e092"
    sha256 cellar: :any, x86_64_linux:      "c7b38645e7aa26a9694a8b02d4a6fea4bc03636cebdfa17e25329dbd3bbceb3f"
  end

  depends_on "pkgconf" => :build
  depends_on "bdw-gc"
  # `v sqlite` and the new-in-0.5.2 `v bug` tool import `db.sqlite`, whose C
  # header is gated on `$pkgconfig('sqlite3')`. Provide sqlite3.pc so it builds.
  uses_from_macos "sqlite"

  conflicts_with "v", because: "both install `v` binaries"

  resource "vc" do
    # The vc repo (https://github.com/vlang/vc) contains bootstrapping compiler sources.
    # When updating vlang, find the vc commit whose message matches this release:
    #   [v:master] <vlang commit SHA> - V <version>
    # Then use that vc commit's SHA in the URL below.
    url "https://github.com/vlang/vc/archive/18557c3625aff4d8d11afe56d7a72a275d604ef1.tar.gz"
    sha256 "02298d71760e8559136a7bab460fefb4e80d235620cf4a4c243010639c5b9861"
  end

  resource "markdown" do
    url "https://github.com/vlang/markdown/archive/55292d1aa5dc2ba79d53e3430306755a56d91b6b.tar.gz"
    sha256 "47e429f3c66cc59898e0f3ae50045251fb52089e40b0a93c128c3775908cdfdd"
  end

  # upstream discussion, https://github.com/vlang/v/issues/16776
  patch :DATA

  deny_network_access!

  def install
    # upstream-recommended packaging, https://github.com/vlang/v/blob/master/doc/packaging_v_for_distributions.md
    %w[up self].each do |cmd|
      (buildpath/"cmd/tools/v#{cmd}.v").delete
      (buildpath/"cmd/tools/v#{cmd}.v").write <<~EOS
        println('ERROR: `v #{cmd}` is disabled. Use `brew upgrade #{name}` to update V.')
      EOS
    end

    # `v share` requires X11 on Linux, so don't build it. `v bug`'s generated C
    # also fails to compile on Linux in 0.5.2 (a `#undef L_tmpnam` collision
    # breaks glibc's <stdio.h>), so skip that tool on Linux too.
    # Upstream issue: https://github.com/vlang/v/issues/28108
    if OS.linux?
      mv "cmd/tools/vshare.v", "vshare.v.orig"
      mv "cmd/tools/vbug-report.v", "vbug-report.v.orig"
    end

    resource("vc").stage do
      system ENV.cc, "-std=c99", "-w", "-o", buildpath/"v1", "v.c", "-lm", "-lpthread"
    end

    bootvfflag = OS.linux? ? ["-cc", ENV.cc] : []
    system "./v1", "-no-parallel", "-o", buildpath/"v2", "-prod", *bootvfflag, "cmd/v"
    system "./v2", "-nocache", "-o", buildpath/"v", "-prod", "-d", "dynamic_boehm", *bootvfflag, "cmd/v"
    rm ["./v1", "./v2"]

    resource("markdown").stage("#{Dir.home}/.vmodules/markdown")
    # `v -prod build-tools` regressed in 0.5.2: building some tools with `-prod`
    # (LTO) exhausts memory and crashes the build. Build the tools without
    # `-prod`; the `v` binary itself is still built with `-prod` above.
    # Upstream issue: https://github.com/vlang/v/issues/28108
    system "./v", "-d", "dynamic_boehm", *bootvfflag, "build-tools"
    if OS.linux?
      mv "vshare.v.orig", "cmd/tools/vshare.v"
      mv "vbug-report.v.orig", "cmd/tools/vbug-report.v"
    end

    (buildpath/"cmd/tools/.disable_autorecompilation").write ""
    # Cache of the macOS SDK lookup, which records the build-time `PATH` with Homebrew's shims
    rm "cmd/tools/v3_macos_sdk_root" if OS.mac?

    libexec.install "cmd", "GNUmakefile", "thirdparty", "v", "v.mod", "vlib"
    bin.install_symlink libexec/"v"
    pkgshare.install "examples"

    generate_completions_from_executable(bin/"v", "complete", "setup", shells: [:bash, :zsh, :fish, :pwsh])
  end

  test do
    require "utils/linkage"

    cp pkgshare/"examples/hello_world.v", testpath
    system bin/"v", "-o", "test", "hello_world.v"
    assert_equal "Hello, World!", shell_output("./test").chomp
    assert !Utils.binary_linked_to_library?("test", formula_opt_lib("bdw-gc")/shared_library("libgc")),
            "v should not produce binary dynamically linked to bdw-gc! Check the patch in the formula!"
  end
end

__END__
diff --git a/vlib/builtin/builtin_d_gcboehm.c.v b/vlib/builtin/builtin_d_gcboehm.c.v
--- a/vlib/builtin/builtin_d_gcboehm.c.v
+++ b/vlib/builtin/builtin_d_gcboehm.c.v
@@ -127,42 +127,14 @@
 } $else {
 	$if macos || linux {
 		#flag -DGC_BUILTIN_ATOMIC=1
-		#flag -I @VEXEROOT/thirdparty/libgc/include
-		$if (prod && !tinyc && !debug) || !(amd64 || arm64 || i386 || arm32 || rv64) {
+		#flag -I @@HOMEBREW_PREFIX@@/include
+		$if (!macos && prod && !tinyc && !debug) || !(amd64 || arm64 || i386 || arm32 || rv64) {
 			// TODO: replace the architecture check with a `!$exists("@VEXEROOT/thirdparty/tcc/lib/libgc.a")` comptime call
 			#flag -DALL_INTERIOR_POINTERS=1
 			#flag @VEXEROOT/thirdparty/libgc/gc.o
 		} $else {
 			$if !use_bundled_libgc ? {
-				$if macos {
-					$if tinyc {
-						$if arm64 || amd64 {
-							// tcc can leave bundled static GC archive symbols unresolved on macOS 64-bit.
-							#flag @VEXEROOT/thirdparty/tcc/lib/libgc.dylib
-							#flag -Wl,-rpath,"@VEXEROOT/thirdparty/tcc/lib"
-						} $else {
-							// Retain the bundled static archive fallback on other architectures.
-							#flag @VEXEROOT/thirdparty/tcc/lib/libgc.a
-						}
-					} $else {
-						#flag @VEXEROOT/thirdparty/tcc/lib/libgc.a
-					}
-				} $else {
-					$if musl ? {
-						// The bundled tcc libgc archive is built for glibc and
-						// references __data_start/data_start, which musl does
-						// not provide. Alpine installs musl-compatible libgc.
-						$if tinyc {
-							// Prefer the shared library when present: Alpine's
-							// static libgc archive can leave weak data segment
-							// probes unresolved under tcc.
-							#flag $when_first_existing("/usr/lib/libgc.so", "/usr/local/lib/libgc.so", "/lib/libgc.so")
-						}
-						#flag -lgc
-					} $else {
-						#flag @VEXEROOT/thirdparty/tcc/lib/libgc.a
-					}
-				}
+				#flag @@HOMEBREW_PREFIX@@/lib/libgc.a
 			}
 		}
 		$if macos {
