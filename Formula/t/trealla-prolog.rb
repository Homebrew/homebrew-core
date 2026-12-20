class TreallaProlog < Formula
  desc "Compact and efficient ISO Prolog interpreter written in plain old C"
  homepage "https://github.com/trealla-prolog/trealla-prolog"
  url "https://github.com/trealla-prolog/trealla-prolog/archive/refs/tags/v4.1.39.tar.gz"
  sha256 "69aff8679607762e4671bc88848fc94cdb5cc9353f7c0f9e4394f7956ee934d5"
  license "MIT"
  head "https://github.com/trealla-prolog/trealla-prolog.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "deff1bfd5a86558cb01a9eae25ed8998bf50ea35bfe04db3c48df7ca49c53170"
    sha256 arm64_golden_gate: "8fc3733f5563d3aae563cc9a9fbb1ed4e00c1c341fa38ccd355a8f3e8492bd21"
    sha256 arm64_tahoe:       "046f51e7fbc65539d5b80e3c292718f40b80323723f004733e893f136c240d0b"
    sha256 arm64_sequoia:     "68ae1c73a47f09378a809f20c0186f55990b97544524aa2080ea0922d71b2209"
    sha256 arm64_linux:       "782e45799dd93a7280de3ef97a0ea5029a4c3efc2343cef129320d26d1e5ed0c"
    sha256 x86_64_linux:      "1dd767ab478ccabcedcda5611294799be81d6036dd162a5a61a203a09dea10ee"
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
