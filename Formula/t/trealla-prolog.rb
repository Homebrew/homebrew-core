class TreallaProlog < Formula
  desc "Compact and efficient ISO Prolog interpreter written in plain old C"
  homepage "https://github.com/trealla-prolog/trealla-prolog"
  url "https://github.com/trealla-prolog/trealla-prolog/archive/refs/tags/v4.2.18.tar.gz"
  sha256 "773b591044c11923e93f31d9cf4e4ee926af556f013e1814db366003b8ca4623"
  license "MIT"
  head "https://github.com/trealla-prolog/trealla-prolog.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "58ea7e8290a11885814f65bdad77090a9d6a186912b0327504750be36696d69b"
    sha256 arm64_golden_gate: "bd253b535293e385f01196a04cabebdf9735547db4c9799d7bb50efe52a66b5a"
    sha256 arm64_tahoe:       "386e3e1d3effc7baf2cd8f42476a5a5f79348990d5bed492cb47a9d345bd08ea"
    sha256 arm64_sequoia:     "f4d6e87253d75c0b99b757f69d3315d67f19b3bc906bc9dd5b0637b01550b3e6"
    sha256 arm64_linux:       "ba4d43460d1c2f075343841a7a019549bd747b5589cf4072ccb7ba64d21f8fd5"
    sha256 x86_64_linux:      "6901c90f9b2c31278455e68bb29c18c823e8c59bc9626b339b48a89b6743fc13"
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
