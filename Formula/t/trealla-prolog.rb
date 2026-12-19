class TreallaProlog < Formula
  desc "Compact and efficient ISO Prolog interpreter written in plain old C"
  homepage "https://github.com/trealla-prolog/trealla-prolog"
  url "https://github.com/trealla-prolog/trealla-prolog/archive/refs/tags/v4.1.35.tar.gz"
  sha256 "807c4098cd673ea0c0163a4b43e6c23a753d859b3e49fb84848c4f456897315c"
  license "MIT"
  head "https://github.com/trealla-prolog/trealla-prolog.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "3d667b516384417d22645a7ddc4a775f8c3c7033cf72b93edcdc61deae401d6d"
    sha256 arm64_golden_gate: "080638f3b04050c7069cc93e834185b0177eaee7eb9e7bd1faf9364efd1a4a83"
    sha256 arm64_tahoe:       "32f30eda96cc13e74792632a50924c5b95ef6eaed354ac199307e0f06c903965"
    sha256 arm64_sequoia:     "9a24f476a6cd11d64a725e6517545b7b2577200ec03e8cdc726dca283959b50b"
    sha256 arm64_linux:       "42467b8a5f1b8d6dfee6e9278339fa0ce77e6c747923b6e9a70df59814818718"
    sha256 x86_64_linux:      "79a4e92fb5c10e975e1b62ef28a0a7c107ef4b2367307b80d5970c2a1cf1a39c"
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
