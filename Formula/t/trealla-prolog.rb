class TreallaProlog < Formula
  desc "Compact and efficient ISO Prolog interpreter written in plain old C"
  homepage "https://github.com/trealla-prolog/trealla-prolog"
  url "https://github.com/trealla-prolog/trealla-prolog/archive/refs/tags/v4.2.24.tar.gz"
  sha256 "855cb83ac19cfa17a7b96aad6942508d1c2893eca25b40db578876653e2dca3f"
  license "MIT"
  head "https://github.com/trealla-prolog/trealla-prolog.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "32afe8e0c63f63cb0dd5412b3b6c5cb064f6dc754e415e4027020f2fa94de486"
    sha256 arm64_golden_gate: "e0a80ad0cd9df8f22dc10bf552c140bb4e93ed213a7b3793b58af22d7b4b0ccd"
    sha256 arm64_tahoe:       "e4f36390c4bfe6117a6663498dac83dc4842dc939e7160174521979d2d269de8"
    sha256 arm64_sequoia:     "53af58d3f5afb10c55e5bc2cc1f35de473116cd36f83b6eda46ac3a2e78efce8"
    sha256 arm64_linux:       "3b47c5c1b95d2c6b365f11b205e01563490b535ac356d6a91702d42d6bc7cf3f"
    sha256 x86_64_linux:      "b9aa525da786f189b4514f24482d76479e480ad23d5e049430b061b4a5db26c8"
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
