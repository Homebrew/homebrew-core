class Ngs < Formula
  desc "Powerful programming language and shell designed specifically for Ops"
  homepage "https://ngs-lang.org/"
  url "https://github.com/ngs-lang/ngs/archive/refs/tags/v0.3.1.tar.gz"
  sha256 "6a7fdd1f87516c25bd9482ac3e2d553e79956bcaba1226d1d1b57f6c3c12dcf6"
  license "GPL-3.0-only"
  head "https://github.com/ngs-lang/ngs.git", branch: "master"

  bottle do
    manifest_sha256 "d3867a59936bb7f469e721096abd53506c5d0bdcc1a1cfcf45a6318ed57c0049"
    sha256 arm64_golden_gate: "e1f54e5120b87b8593736167cf2f051a31d93ae4edfa5a6b87dd4bdeccaffe7a"
    sha256 arm64_tahoe:       "b90620aa84a594cc8a265ea7b108d771c8af226c6faddc672bd71749f6674f03"
    sha256 arm64_sequoia:     "468fffe8c394fa6fd27a160328d0f9b93ba7c33d6d46b11cd2ccfc5c1b8fb6c6"
    sha256 arm64_linux:       "6f4f0c331ff8cff88f2e6408359f9206318a26b7b517626ab122c1f8b33e3174"
    sha256 x86_64_linux:      "3531a16824858de8cc15840228e8b4799aeca2b9f8b8993d3a822b46a4871012"
  end

  depends_on "cmake" => :build
  depends_on "pandoc" => :build
  depends_on "peg" => :build
  depends_on "pkgconf" => :build
  depends_on "bdw-gc"
  depends_on "json-c"
  depends_on "pcre2"

  uses_from_macos "libffi"

  on_macos do
    depends_on "gnu-sed" => :build
  end

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    assert_match "Hello World!", shell_output("#{bin}/ngs -e 'echo(\"Hello World!\")'")
  end
end
