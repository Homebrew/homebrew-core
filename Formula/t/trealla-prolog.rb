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
    manifest_sha256 "1b31d2c2c7eaadecf9a440e75e220df9fbf8e0c94f62b4943e5b920fe346ea06"
    sha256 arm64_golden_gate: "8517f2ed51b0292d46ce49423da81465a23aeca17eaee6808d459c862f864d25"
    sha256 arm64_tahoe:       "8af46e9e2617b874870cf400262078941f153549827c8ff3d29ea9b8fba55e9e"
    sha256 arm64_sequoia:     "194c329ffa5199e9fc22a2159602e43e4786d918831a77b5cd37d1477306cd30"
    sha256 arm64_linux:       "325921f1edaa17b10a24d399d220de226752d59200522d8a714bf9bd1efbe88e"
    sha256 x86_64_linux:      "2b70d5dd85252dcb54422415c9bc94264743bc3209c77231c534a6b12f22c4fa"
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
