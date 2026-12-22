class TreallaProlog < Formula
  desc "Compact and efficient ISO Prolog interpreter written in plain old C"
  homepage "https://github.com/trealla-prolog/trealla-prolog"
  url "https://github.com/trealla-prolog/trealla-prolog/archive/refs/tags/v4.2.2.tar.gz"
  sha256 "6f45dcf486e877b816b60d26dbf16a9ea30837ee101d5c177c1b8c37cc16c0fc"
  license "MIT"
  head "https://github.com/trealla-prolog/trealla-prolog.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "d0f29f25dd509a9d292028010251700a314e62b50f178bc8e6f2bdf0fb5fbf49"
    sha256 arm64_golden_gate: "57899aef5c6d2414f07887c5cf0a10b2747b1ab6b086f29227e3b0235472423b"
    sha256 arm64_tahoe:       "7858115f29a1a90ffadba73c257c56bccb3e0e2700b331112cd25c76670c90a7"
    sha256 arm64_sequoia:     "ccfbca3c2e86f3f2cd169bf71d5fc6462f5dca59d8b2f5331c431685673bf203"
    sha256 arm64_linux:       "b2f862d5348798d2e435f8193f00c4361c28fb9bd2b826c332d0d3e265f3e04d"
    sha256 x86_64_linux:      "9781f707ac457c32f43228a654fa29191be7e794f990f53ec249590a04e1ebdb"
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
