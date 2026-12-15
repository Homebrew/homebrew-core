class TreallaProlog < Formula
  desc "Compact and efficient ISO Prolog interpreter written in plain old C"
  homepage "https://github.com/trealla-prolog/trealla-prolog"
  url "https://github.com/trealla-prolog/trealla-prolog/archive/refs/tags/v4.1.12.tar.gz"
  sha256 "918ec36c319cab9efe50a54397a7dea3b5994614ee27b5489bff9a6018d0ae4f"
  license "MIT"
  head "https://github.com/trealla-prolog/trealla-prolog.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "d5172afb89fc51cbcb71b7d7f6ac365d30358265205160373b1b8482e326ff01"
    sha256 arm64_golden_gate: "c5ef1b85603d83960d55356458ab81b03dc2ffb6a0c099753c916f6fddffaa23"
    sha256 arm64_tahoe:       "b66fa8cdb975b3e1778003f2d7566fc580453485d755b9562bc794bd581de897"
    sha256 arm64_sequoia:     "e686f6f9155a4c1e23b0fca590eb004e81d63a1789474db769ccbf755cd0987c"
    sha256 arm64_linux:       "cc84bd4f3c979294488562c1b2dbb24c3cdab5684cf5b9627435f4324da234fc"
    sha256 x86_64_linux:      "b246c94e562f07e90bbcfd57db38385a96281403eb1725a49867d4cab9ead10c"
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
