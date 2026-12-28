class TreallaProlog < Formula
  desc "Compact and efficient ISO Prolog interpreter written in plain old C"
  homepage "https://github.com/trealla-prolog/trealla-prolog"
  url "https://github.com/trealla-prolog/trealla-prolog/archive/refs/tags/v4.2.12.tar.gz"
  sha256 "40c28d1870ed11047fbcac27d8b329596e9ad238c0bd84c62c4fba7f38205fcc"
  license "MIT"
  head "https://github.com/trealla-prolog/trealla-prolog.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "63b61ee4630285349d3ee921bbb1fec3a5b91fef73447d622e2ab45e9eb053ec"
    sha256 arm64_golden_gate: "8be3c45db43cc5c04d558f15a10b5760fcb57b1baf8b68337c8333987b956a88"
    sha256 arm64_tahoe:       "ac72f95db5769b0b8732eabfbabfb6af023a3983eedddfd200fde1bb36740c14"
    sha256 arm64_sequoia:     "69b86071a52e88520f4a3356ab558b95341399a68dc107e8f71f8eb7c346bf91"
    sha256 arm64_linux:       "14804b1291c97c75ae0186906e1cdfa4dc462aa15be117293228cecc824965fc"
    sha256 x86_64_linux:      "feb8a05b43b29816467a0f4d4adae1d2d0c6f6448f486fd914225e79787c9eb2"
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
