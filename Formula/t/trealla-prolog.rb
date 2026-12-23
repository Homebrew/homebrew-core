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
    manifest_sha256 "b008a3a626b4ae8f03bd578b306cd12177e0340bfcc0a1525e60223d2b1d4b53"
    sha256 arm64_golden_gate: "e5b48105abfc20e7b38a51237648ff28c4ce1c9b267573a8d71b8a6dcfbd563b"
    sha256 arm64_tahoe:       "8edd1d116ad3bafe5fe0570d4b4621f3327b172bd9c07307720201bbc0193112"
    sha256 arm64_sequoia:     "74fe1fa7bbf0becae652b426472b96491f755ecd47f77f18558ffce871ac6634"
    sha256 arm64_linux:       "b0b7aaadaadb046facd915c5ec0a0347ea0e6cb163c89e236187373029b15bcc"
    sha256 x86_64_linux:      "784b56e3722990e55685a85eb692c04bd8c0670b4fac80be3eadd40ebf1df32b"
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
