class TreallaProlog < Formula
  desc "Compact and efficient ISO Prolog interpreter written in plain old C"
  homepage "https://github.com/trealla-prolog/trealla-prolog"
  url "https://github.com/trealla-prolog/trealla-prolog/archive/refs/tags/v4.2.13.tar.gz"
  sha256 "51afb9ee6517788e62437032c0db1e3b94df7d515e2e7c83b181200aaab291bf"
  license "MIT"
  head "https://github.com/trealla-prolog/trealla-prolog.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "a72a803f88d26710d466fdca61d5e56fbe5615cc19c7943b1f163a200bb3521a"
    sha256 arm64_golden_gate: "de0ee72272ac128e8f42243302d3697ebf66b8ac77ad7dc139ba02b48470886c"
    sha256 arm64_tahoe:       "95ce874c587a8e0f45036af794e16bb41656829fda24729d1ab56b346f013907"
    sha256 arm64_sequoia:     "985bed43734e3684af656a187ad1e91015d7422e4ab16ea6c18759629d5a54ec"
    sha256 arm64_linux:       "8346f2feb4cb2b1c2aaad2889a6d1e90b0abbdcfd9727f88be1bea2f43ada5da"
    sha256 x86_64_linux:      "559a06d57d4e60a4dbda0fc5f6ba465438c02d646ee9d6488407b5f7bc29ed3f"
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
