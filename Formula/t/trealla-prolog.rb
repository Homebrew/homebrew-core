class TreallaProlog < Formula
  desc "Compact and efficient ISO Prolog interpreter written in plain old C"
  homepage "https://github.com/trealla-prolog/trealla-prolog"
  url "https://github.com/trealla-prolog/trealla-prolog/archive/refs/tags/v3.15.52.tar.gz"
  sha256 "5de778ea35e228a343e92828db7ebbbde506d00006284034f3fffe853d58ab26"
  license "MIT"
  head "https://github.com/trealla-prolog/trealla-prolog.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "fab798aad3efb0fb3a6184b377bb5ea5dbba9100e3787ea0515c064ff5ea533e"
    sha256 arm64_golden_gate: "d4273bb9d09112ba72ef5f3c089304cbd6b1f6bfb03646a44fbdb13cc2e7b6e9"
    sha256 arm64_tahoe:       "8e84fa9d2ae1d3256cbb939cdbe70f6a2cca4200c916369e4c07666b9fdcaece"
    sha256 arm64_sequoia:     "7cc67ed5d3095b268c9dd35b837988b06d0185222a64b20f4b82837bc99f9efd"
    sha256 arm64_linux:       "49600cc5ea4e844d2051b13d01e32dd19bdb1a31bf461b9afcb7de560e753cb9"
    sha256 x86_64_linux:      "c7736727c3364d2a847d81c6f4b76c341e4d3124a99c44630606a6dc7e18ccba"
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
