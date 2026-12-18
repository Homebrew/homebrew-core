class TreallaProlog < Formula
  desc "Compact and efficient ISO Prolog interpreter written in plain old C"
  homepage "https://github.com/trealla-prolog/trealla-prolog"
  url "https://github.com/trealla-prolog/trealla-prolog/archive/refs/tags/v4.1.31.tar.gz"
  sha256 "a406f3c6e174b852ee9e89c823520ce6e3fd3c7eed12837e70d3013ec82c92e2"
  license "MIT"
  head "https://github.com/trealla-prolog/trealla-prolog.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "d8cf0ddea699da92efbccd1c355c41014c91f6e36d6f30ae205e570b1017fe63"
    sha256 arm64_golden_gate: "8e10542f7492f2d48257f94250b6d698075e04c08561dac4fe04cf24f347dfa9"
    sha256 arm64_tahoe:       "b04abeab4d68b060a544f933c119e4ba835fc0a05076099e62381a85f7aecf72"
    sha256 arm64_sequoia:     "f1bee84f7ccbcd211d62e31f99fdaa62dd67d17c418429cb3413d9b5acfda653"
    sha256 arm64_linux:       "5e314bd6e6e99954f01880297ae63e3e231495f3bf17c5dd7fccac4d44c507a1"
    sha256 x86_64_linux:      "012d0bc139a922237f8d5ba16340bc2f42d830fc4d36ce6a6b39454f6506ef73"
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
