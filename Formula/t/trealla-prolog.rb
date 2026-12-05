class TreallaProlog < Formula
  desc "Compact and efficient ISO Prolog interpreter written in plain old C"
  homepage "https://github.com/trealla-prolog/trealla-prolog"
  url "https://github.com/trealla-prolog/trealla-prolog/archive/refs/tags/v4.0.2.tar.gz"
  sha256 "9e89cf77d6e29404b63254d8760063fb8c959e7114eb3a40aa44dc39bdb12760"
  license "MIT"
  head "https://github.com/trealla-prolog/trealla-prolog.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "b6a7dfb98ae3a34394cebe163b549f0e0949c27b458c4ebf9048f40d4763bbaa"
    sha256 arm64_golden_gate: "669946d957d09329981c50ee749a7322490c719acd8f338ef1a9d3ce1bf6185e"
    sha256 arm64_tahoe:       "35b4b164dffce9cdcf4a05f4832f5aff6edf58050a527ea71fd48748f40fced0"
    sha256 arm64_sequoia:     "85d6d958a31569cf09c49de211e30918f7fcbdb7651f22291a5812c54ba3d9c6"
    sha256 arm64_linux:       "af899e8696c8fbc9c48053348455181decbd218d7677ecfd68c42a54b8edfaaa"
    sha256 x86_64_linux:      "695d03ab2a3f7ebdb9e316a560e96b9a185b62c13cdb590f9559334befb2dc0c"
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
