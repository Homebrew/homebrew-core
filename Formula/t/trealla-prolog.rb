class TreallaProlog < Formula
  desc "Compact and efficient ISO Prolog interpreter written in plain old C"
  homepage "https://github.com/trealla-prolog/trealla-prolog"
  url "https://github.com/trealla-prolog/trealla-prolog/archive/refs/tags/v4.0.12.tar.gz"
  sha256 "27d6d055d6d0adb034814a394c3b1c045ee0d33ac1d5ec9b81bd93288b3a2182"
  license "MIT"
  head "https://github.com/trealla-prolog/trealla-prolog.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "74bdc4cd273477085aae72b9ccb582fa1ca641f8ced9e7f100693da88f5520d0"
    sha256 arm64_golden_gate: "d00e2bf82de740187e0abdf4aa58c261cf35e06d9664926d9de6ed80cade6375"
    sha256 arm64_tahoe:       "cd4bac043e88f3876b6982c714b8a0710742abdbc1a4747725ebf2e12112259b"
    sha256 arm64_sequoia:     "10abb822ad0bb560835584bacbd3f9c81924dbebc3d403c0b0faeb20ff19c528"
    sha256 arm64_linux:       "53fc733c6ef07be49958423faa5fe22ccc51689aa1844456a8919d12b4a1bc66"
    sha256 x86_64_linux:      "55fbc083f88c853cbb911912092014e395038da3fd278b557508b1e312fb1ead"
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
