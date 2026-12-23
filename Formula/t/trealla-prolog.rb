class TreallaProlog < Formula
  desc "Compact and efficient ISO Prolog interpreter written in plain old C"
  homepage "https://github.com/trealla-prolog/trealla-prolog"
  url "https://github.com/trealla-prolog/trealla-prolog/archive/refs/tags/v4.2.10.tar.gz"
  sha256 "22f329037424d9b03484b901cf293d5e692685830fd1acd2f74ad65db78a24ad"
  license "MIT"
  head "https://github.com/trealla-prolog/trealla-prolog.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "b1825963c333a28f29f3d1f2ff3a8a8907ccf776eb635dbdf6ebd1f8bf656201"
    sha256 arm64_golden_gate: "791930a7f62ca29856ecd48af950f6daad8f64583bf86cd7f6beb9dfe5a31ba7"
    sha256 arm64_tahoe:       "41ce17ae67fc432a562e56e1b499d1acd38b5d4996e8a0168a8716fb4f96a3fb"
    sha256 arm64_sequoia:     "b7ab038a8418b3d3dd4143bef4ec8a816aabc177ea94612338fce2b455151d60"
    sha256 arm64_linux:       "f9cb317bfaf96f87d804327dc2a8333828434109dea17dce2b43f5cd48fcd668"
    sha256 x86_64_linux:      "c4f5d03397cef12b938b98abadb1d7533e7191aa7033fa0ff04246eb6c794ea7"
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
