class TreallaProlog < Formula
  desc "Compact and efficient ISO Prolog interpreter written in plain old C"
  homepage "https://github.com/trealla-prolog/trealla-prolog"
  url "https://github.com/trealla-prolog/trealla-prolog/archive/refs/tags/v4.0.38.tar.gz"
  sha256 "fae3772da00a247df8dba7d75dc135c22d08e9df56af12dcf52f62e29efa41a3"
  license "MIT"
  head "https://github.com/trealla-prolog/trealla-prolog.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "44bde7d29c8d9fe580188c3a06b318f812d6658b577db794262f0e99216f7c8f"
    sha256 arm64_golden_gate: "2f510f23e8f4fbcc4c891c38983a71ef5abb7b524f9185ac9cfdf3f2e53919e2"
    sha256 arm64_tahoe:       "79db9cb5832ff3df481812fa48fab690a35cb94286602ec3a5cc4ff5a23c4f3a"
    sha256 arm64_sequoia:     "07691ef5fdd1c127465e0cf794b3c71efae8f075a10440adc2c3e9d594670dee"
    sha256 arm64_linux:       "9c384d38dc45015b4cd0222d3801a6826cd424fd4e760f09f62fdb0116f72142"
    sha256 x86_64_linux:      "3d6cb8f99448f5494ea5ecc8ad1389e1e8c28e4ef62c017b6c37892534f3f182"
  end

  depends_on "openssl@4"

  uses_from_macos "libedit"
  uses_from_macos "libffi"

  deny_network_access!

  def install
    args = ["PREFIX=#{prefix}", "OPENSSL=openssl@4"]
    # macOS keeps ffi.h in an ffi/ subdirectory, which the build's plain
    # `#include <ffi.h>` misses. TARGET_CFLAGS is the makefile's append hook.
    args << "TARGET_CFLAGS=-I#{MacOS.sdk_path}/usr/include/ffi" if OS.mac?
    system "make", "install", *args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tpl --version")

    assert_equal "42", shell_output("#{bin}/tpl -g 'X is 6*7, write(X), halt'").chomp

    # library(assoc) is not embedded in the binary, so this also proves the
    # installed library path was baked in correctly.
    goal = "use_module(library(assoc)), list_to_assoc([a-1, b-2], A), " \
           "get_assoc(b, A, V), write(V), halt"
    assert_equal "2", shell_output("#{bin}/tpl -g '#{goal}'").chomp
  end
end
