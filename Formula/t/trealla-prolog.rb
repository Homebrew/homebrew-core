class TreallaProlog < Formula
  desc "Compact and efficient ISO Prolog interpreter written in plain old C"
  homepage "https://github.com/trealla-prolog/trealla-prolog"
  url "https://github.com/trealla-prolog/trealla-prolog/archive/refs/tags/v4.0.27.tar.gz"
  sha256 "f119b2468ba1e015e8056bb68e252daeda4ebb05e4b1e8666e6149b863c30b50"
  license "MIT"
  head "https://github.com/trealla-prolog/trealla-prolog.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "9f324ead537cdba5facf58f8dff49040eddd2f1df75e1574cd7c74f55ec08c44"
    sha256 arm64_golden_gate: "f27926a5f23a275ff5907761dd2ab7d3f8c8ca3171d71e28f15158739b68caf6"
    sha256 arm64_tahoe:       "60e3ebebc2bf74adae520bf47f7ba6e434b8041f610fe9b0d25f9501b3356603"
    sha256 arm64_sequoia:     "0571a3004901d330228e486bc1c8c7940d63c0e37625850327cd8eb816a0883f"
    sha256 arm64_linux:       "4ac6503eedbd640a71451260913f1b3e5b99ebe612bf19c4b0b5b85d66343662"
    sha256 x86_64_linux:      "936fc954b10850889dca7081bc4b59496d7f0feb43e946ec707ea6c4d2c39d02"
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
