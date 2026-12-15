class TreallaProlog < Formula
  desc "Compact and efficient ISO Prolog interpreter written in plain old C"
  homepage "https://github.com/trealla-prolog/trealla-prolog"
  url "https://github.com/trealla-prolog/trealla-prolog/archive/refs/tags/v4.1.12.tar.gz"
  sha256 "918ec36c319cab9efe50a54397a7dea3b5994614ee27b5489bff9a6018d0ae4f"
  license "MIT"
  head "https://github.com/trealla-prolog/trealla-prolog.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "bc12b5b59d740ba6bb844af5e091ca817ba97b269c0acddeb3777eda99177a16"
    sha256 arm64_golden_gate: "c14c6fab376a4bfd5148be74366fced27c15067cf9e90d6fb40ac460e84899f9"
    sha256 arm64_tahoe:       "b09d40e2e796da6e1d6c10b5435a0871dea3231bc1513599ea68b7e1c023f71a"
    sha256 arm64_sequoia:     "8db9e048e069b9a1a28a0cb6b30ed5992aa396db9c7601a1591bedb03de40da4"
    sha256 arm64_linux:       "d8cdccd01045573e8dc307275a2d6aac374a99ef29fb64af4384d15783913005"
    sha256 x86_64_linux:      "31e15c331554b324d0befebaa2eaa3494ca98ae4b6fe70842f3c40301cfdc548"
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
