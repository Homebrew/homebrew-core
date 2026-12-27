class TreallaProlog < Formula
  desc "Compact and efficient ISO Prolog interpreter written in plain old C"
  homepage "https://github.com/trealla-prolog/trealla-prolog"
  url "https://github.com/trealla-prolog/trealla-prolog/archive/refs/tags/v4.2.11.tar.gz"
  sha256 "9ffbb9f8fcebaf14d67be876bf85e078a17837859e8c6fd2901ce76560f1730c"
  license "MIT"
  head "https://github.com/trealla-prolog/trealla-prolog.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "81d8a0df913fc28b9aa44f377a97821344df3d4758d47d6c50e70dea29f315b4"
    sha256 arm64_golden_gate: "7a681fd04c88b70e7125c1f554aa250149a5af90d66929bd6a212c20420c3883"
    sha256 arm64_tahoe:       "8962d9b857a6ee4d44606a7685c253d86e49667fde461358c4e7d15b1a991948"
    sha256 arm64_sequoia:     "774d79a2931c78c32d1e96ca15cab081f5c4a0b772a1117323efe700c44461fd"
    sha256 arm64_linux:       "2074a1c6551d5f262bfc3a8aa21096acdfcbc9be1fc91e467a0157bf083ccfce"
    sha256 x86_64_linux:      "1f4215dbafb9bb0a60c2e899f87c7d695bda1eaf6aacec39f7e94f6be1a7b76e"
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
