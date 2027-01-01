class TreallaProlog < Formula
  desc "Compact and efficient ISO Prolog interpreter written in plain old C"
  homepage "https://github.com/trealla-prolog/trealla-prolog"
  url "https://github.com/trealla-prolog/trealla-prolog/archive/refs/tags/v4.2.20.tar.gz"
  sha256 "00b34e8b515693f5ed293a7f71e59b76ce5c3215213f1fc6075892c66beb3683"
  license "MIT"
  head "https://github.com/trealla-prolog/trealla-prolog.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "34ffc8c084502d9ae0dabedba8bd66b85168153c58aae093cd69dab8a3261a5b"
    sha256 arm64_golden_gate: "7a0f1c06f8a7e64a4cedf6cc5ade377e877b9731c4fbcef24265be02f9ea0413"
    sha256 arm64_tahoe:       "fae4e862367978b9301f16d64077658ca10f4d1d77cb4fb54120e50d005e752b"
    sha256 arm64_sequoia:     "3f89ccf944994907e589c6382d20596ce71a5b66d18e179bac00c812654dc275"
    sha256 arm64_linux:       "367c882f5b2486672c1399a47e99195940037547a0e53d0369b25ea16b41df39"
    sha256 x86_64_linux:      "18b212cb611a7a729c1c85b3c12ae2f2bce75ce7bd3b95a062bf9916ac4cc0f8"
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
