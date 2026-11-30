class TreallaProlog < Formula
  desc "Compact and efficient ISO Prolog interpreter written in plain old C"
  homepage "https://github.com/trealla-prolog/trealla-prolog"
  url "https://github.com/trealla-prolog/trealla-prolog/archive/refs/tags/v3.15.58.tar.gz"
  sha256 "580188a1f54acf2641d463c6edbc43da7b7c95185ec35679085d4745cc4f7af9"
  license "MIT"
  head "https://github.com/trealla-prolog/trealla-prolog.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "e949e4a6fc3eef42f6b54984e4e4a11ab58152ed1d238164b857fcff2a95b618"
    sha256 arm64_golden_gate: "a58c8273899711000bf1513f1e51e5586bbca235fbbc8bdc717afbf2c7bda0a5"
    sha256 arm64_tahoe:       "984000004d56e43ffea81a0603b5fc20d7b46c857546221f93d1a2cdd2d2c7f3"
    sha256 arm64_sequoia:     "5bf65f06cbb530ae3599a426625f435fa988985b9d08b2c16f5bcaca5576a54f"
    sha256 arm64_linux:       "7e70c0e8b6402598a3b980ab77e80d8b5024b1efb85e19831bd9de55c131d7d5"
    sha256 x86_64_linux:      "9cad146eeff5f191574b1c5bd40ff95558af66513e43107d02d96783b06c9f9f"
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
