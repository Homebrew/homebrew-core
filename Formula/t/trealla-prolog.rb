class TreallaProlog < Formula
  desc "Compact and efficient ISO Prolog interpreter written in plain old C"
  homepage "https://github.com/trealla-prolog/trealla-prolog"
  url "https://github.com/trealla-prolog/trealla-prolog/archive/refs/tags/v4.1.24.tar.gz"
  sha256 "3e1f1fb12aba6082a8928670ae790923621c29bee8c74c830c4138b4917bc266"
  license "MIT"
  head "https://github.com/trealla-prolog/trealla-prolog.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "4c3d3d995aad677d0acccf37f246845493709866c16cc23b007026cf25b4f02a"
    sha256 arm64_golden_gate: "ae056739d135778eb009c5e570b0a64d710aa28829b4a074e1199b5d6bae553d"
    sha256 arm64_tahoe:       "11195c234daf62039347525e3d3ffe9a5201346017ec53d82eb8f0af9cfd7a4c"
    sha256 arm64_sequoia:     "ac1d1ddefdbb492692ab7aef70803ee967a0083cbc69ceac40f317e8caad5536"
    sha256 arm64_linux:       "ba72380f9e0c352cd7dcedf1411a1a0271609fd04e7d9f02a0454212bca9bb39"
    sha256 x86_64_linux:      "c644305716437825ec0715df1595749a062bd35daa94b0530d94aa0a9b34872e"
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
