class Ngs < Formula
  desc "Powerful programming language and shell designed specifically for Ops"
  homepage "https://ngs-lang.org/"
  url "https://github.com/ngs-lang/ngs/archive/refs/tags/v0.3.0.tar.gz"
  sha256 "ff25e9b8ec29eff1acd7db043fdfe639c02c039be4d2c4d7cc70194fb37dbe9d"
  license "GPL-3.0-only"
  head "https://github.com/ngs-lang/ngs.git", branch: "master"

  bottle do
    manifest_sha256 "89510a9af12c663d555947c154080a95b548e92a5e68a255a5cf62d381373404"
    sha256 arm64_golden_gate: "4c1898ca63ce2eccff0571d851cce5405e2bdcb1ef6782cecc344c025ade4ffb"
    sha256 arm64_tahoe:       "4a194ab4d93fe2b59674709ac3451f23b828c7d558de8f9fe7f04e5c86f48a00"
    sha256 arm64_sequoia:     "ddf66c11d4aba286f80584064a2f254c6da12f545d9648ea6e8b7bd55a3aae89"
    sha256 arm64_linux:       "07498bdf582f39d18a13ac23aaf4f3427a81e4916492eb45f873921a1dfb0f1a"
    sha256 x86_64_linux:      "261987f6cbf9d57c370e3b9613bfdc37cdd856a14d3a279a149fb3638df5b7eb"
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
