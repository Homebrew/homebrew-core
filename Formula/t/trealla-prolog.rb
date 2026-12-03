class TreallaProlog < Formula
  desc "Compact and efficient ISO Prolog interpreter written in plain old C"
  homepage "https://github.com/trealla-prolog/trealla-prolog"
  url "https://github.com/trealla-prolog/trealla-prolog/archive/refs/tags/v3.15.62.tar.gz"
  sha256 "303e6d6bf7dbbe192ea05a051690248a8702cd7d1e969f27a6aad39bbc9c7341"
  license "MIT"
  head "https://github.com/trealla-prolog/trealla-prolog.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "c136d80a73c81b1dd7a18f85af6a3e8de9e701777fae53656cca8c51e330780a"
    sha256 arm64_golden_gate: "613b44f16d6253c7e3e9c8cfada14f13981007d1c2ba2ba68867587990980e1c"
    sha256 arm64_tahoe:       "0753d3bd487ee95f3d0b34dba9568861fc7425975618575edfc05a8d886f8608"
    sha256 arm64_sequoia:     "027aa41200a35b4cc2c021464d9b0fd002e9d554cb1f71d36512f701e9cb3969"
    sha256 arm64_linux:       "3768a97c8d49bc3adf1bc685374c717ceb40edf5eb8faa2bcc1fa9ab5fa70faa"
    sha256 x86_64_linux:      "4355d412cee7903c81d991084b76dbd253a2478afebce4b4a893403c60fc57c9"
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
