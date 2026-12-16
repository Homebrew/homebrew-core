class TreallaProlog < Formula
  desc "Compact and efficient ISO Prolog interpreter written in plain old C"
  homepage "https://github.com/trealla-prolog/trealla-prolog"
  url "https://github.com/trealla-prolog/trealla-prolog/archive/refs/tags/v4.1.18.tar.gz"
  sha256 "8aff6a0a3a79f7ce2b1e29dcd5b0e279142d8b1a8c8a57922f1fed4807e63bfb"
  license "MIT"
  head "https://github.com/trealla-prolog/trealla-prolog.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "ab0b4ae18530597575c294d4b065e39d355caf8db7fedfe38d8b6174f3d8beea"
    sha256 arm64_golden_gate: "d5cf78b3c6563e1edf623883278f46a045fe475b95aef75e83692c7f114d4977"
    sha256 arm64_tahoe:       "7749cc06bfbf4c53432d6645a2481725c4222b2334cc63616ee6bf9d6e91e13c"
    sha256 arm64_sequoia:     "c97a54dc54c2acd14f4b0247fcefbf1ffad09fdfd46183a978f7f6f80f473560"
    sha256 arm64_linux:       "9bba0e42ef5515d9cda599521c4ccaffb6eb166d764e1c29961c9e48cf25cf05"
    sha256 x86_64_linux:      "74f32bdc838e99ba73c693e704345ca56e0b3ae0d0487d07f04352bb6de82eaa"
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
