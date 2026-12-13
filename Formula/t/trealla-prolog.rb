class TreallaProlog < Formula
  desc "Compact and efficient ISO Prolog interpreter written in plain old C"
  homepage "https://github.com/trealla-prolog/trealla-prolog"
  url "https://github.com/trealla-prolog/trealla-prolog/archive/refs/tags/v4.1.3.tar.gz"
  sha256 "6e486165f734cc5509172f66f61f34364fa02e9b55f65ed7f841d5a32447e5d1"
  license "MIT"
  head "https://github.com/trealla-prolog/trealla-prolog.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "14f0406e35169ff1d0d2bf6438c22d9e2f62c8571e9e34518349fbe89942d944"
    sha256 arm64_golden_gate: "197977bd9b12327bc376998846895683edeeb4a815a681150f452fe71dc98562"
    sha256 arm64_tahoe:       "cea5aa98da351f5d4dadbcc70c91a99f2704065ea2506ceb1c61ac02576b34ac"
    sha256 arm64_sequoia:     "2f83996880d6d6e43a96e90d1982ecd5ca535834fbd3551726192e93844e087d"
    sha256 arm64_linux:       "aa243833a3758821f9226dc106d36e3bf574f86ba9616524974b79e1e4cae502"
    sha256 x86_64_linux:      "7a16ce331419b7f2b29efd6f7744068e7a5a6ebb3c258e5b6e7f4de4c0df8022"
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
