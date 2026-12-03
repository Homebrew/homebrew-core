class TreallaProlog < Formula
  desc "Compact and efficient ISO Prolog interpreter written in plain old C"
  homepage "https://github.com/trealla-prolog/trealla-prolog"
  url "https://github.com/trealla-prolog/trealla-prolog/archive/refs/tags/v4.0.1.tar.gz"
  sha256 "e62bb273ef2f293a3e495b2d91807c8ac326f5ddd5462508c9d05a5ed11551df"
  license "MIT"
  head "https://github.com/trealla-prolog/trealla-prolog.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "30b1e48251e83077f7bcd4ca008fcf2da7ad8b21b4f71a432a2e519d4b05630d"
    sha256 arm64_golden_gate: "ccf1a7e5f54bf068807c3e44667f464ecdac982c4e2564a3a44793e05d2d72e2"
    sha256 arm64_tahoe:       "1513bcecc51dbb07228d77bab775b9afdb77d9ed47a8238002ac4b3972524ce6"
    sha256 arm64_sequoia:     "d39284911702e513f97b672b58e70bee08c3c79bac44d49d099813c30d314887"
    sha256 arm64_linux:       "c6665a7753ce897565412347ce34074ea65876a9aa502ec6c0e9c95102aef406"
    sha256 x86_64_linux:      "8f1fea527014e665346adf1c68dadcfe9c29236854eb16bf67475c3b22697287"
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
