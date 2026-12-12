class TreallaProlog < Formula
  desc "Compact and efficient ISO Prolog interpreter written in plain old C"
  homepage "https://github.com/trealla-prolog/trealla-prolog"
  url "https://github.com/trealla-prolog/trealla-prolog/archive/refs/tags/v4.0.42.tar.gz"
  sha256 "4977f30a8c8b4d52b19ad9d4bc79c86e38155078977db5704a0d76c6b5c1b82b"
  license "MIT"
  head "https://github.com/trealla-prolog/trealla-prolog.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "1004bc0e9ab77e6e9eec6b37d8a46905898d8c3a6283153f3bb121da0a1dd0e8"
    sha256 arm64_golden_gate: "ad6497f228dcc3116702e8a446f52e5d2937c6dd8fb57432c92a246833102f7d"
    sha256 arm64_tahoe:       "5585eaa765eca0d30429493b79bb4d36cfe068e92ca434871992d9f53f575117"
    sha256 arm64_sequoia:     "2d6f3f7234056fb049cb65fa73886879a7bc37b8c30bff6c2186eb58608df570"
    sha256 arm64_linux:       "68b76cad048e98918e1c234075260a74518104197c9ff755314f7dd66b15b760"
    sha256 x86_64_linux:      "7bb3399700791dc25bf7f9a7a92ba9497280a9bf4988199679ed6e1b6ff56946"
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
