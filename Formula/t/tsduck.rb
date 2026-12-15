class Tsduck < Formula
  desc "MPEG Transport Stream Toolkit"
  homepage "https://tsduck.io/"
  url "https://github.com/tsduck/tsduck/archive/refs/tags/v3.46-5001.tar.gz"
  sha256 "17be97da3e64d7777bdb25927930eedb502865163d70bc2cbe83074f01a7ffcf"
  license "BSD-2-Clause"
  head "https://github.com/tsduck/tsduck.git", branch: "master"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    regex(/^v?(\d+(?:[.-]\d+)+)$/i)
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "4777e37f78df1caed2b1e631bf167f71a96034f6de2f212780e2128f4e98cd58"
    sha256 cellar: :any, arm64_golden_gate: "cf0b8da2ee74f6a49fdb897df0ef3450721fa9aa0a183a0c7db5e49298fcfa5f"
    sha256 cellar: :any, arm64_tahoe:       "ec170983665d3a859b580876a097ccb16cbe75a67eb07c2c3463b35130857d73"
    sha256 cellar: :any, arm64_sequoia:     "57c717e68f1f3106fd96fd9eafff95d2cf4a8d5fc63b66e91f10f9ccea84fc81"
    sha256 cellar: :any, arm64_linux:       "cf278e06045b0aac6bf71d175a790e1ff54d8cc3749439ac892af8fb6694bbca"
    sha256 cellar: :any, x86_64_linux:      "be98d61acfb81f2f2924d0a59721c3c05093611374553dc722c4bf1eb2035550"
  end

  depends_on "asciidoctor" => :build
  depends_on "dos2unix" => :build
  depends_on "openjdk" => :build
  depends_on "qpdf" => :build
  depends_on "librist"
  depends_on "libvatek"
  depends_on "openssl@4"
  depends_on "srt"

  uses_from_macos "python" => :build
  uses_from_macos "curl"
  uses_from_macos "libedit"
  uses_from_macos "pcsc-lite"

  on_macos do
    depends_on "gnu-sed" => :build
    depends_on "llvm" => :build if DevelopmentTools.clang_build_version <= 1599
    depends_on "make" => :build # needs make 4+
  end

  on_linux do
    depends_on "zlib-ng-compat"
  end

  # Needs clang 16
  fails_with :clang do
    build 1599
    cause "Requires full C++20 support"
  end

  deny_network_access!

  def install
    if OS.linux?
      ENV["LINUXBREW"] = "true"
      ENV["VATEK_CFLAGS"] = "-I#{formula_opt_include("libvatek")}/vatek"
    else
      library_rpath = rpath(source: lib/"tsduck")
      ENV["LDFLAGS_EXTRA"] = "-Wl,-rpath,#{library_rpath}"
    end
    system "gmake", "NODEKTEC=1", "NOGITHUB=1", "NOTEST=1"
    ENV.deparallelize
    system "gmake", "NODEKTEC=1", "NOGITHUB=1", "NOTEST=1", "install", "SYSPREFIX=#{prefix}"
  end

  test do
    assert_match "TSDuck - The MPEG Transport Stream Toolkit", shell_output("#{bin}/tsp --version 2>&1")
    input = shell_output("#{bin}/tsp --list=input 2>&1")
    %w[craft file hls http srt rist].each do |str|
      assert_match "#{str}:", input
    end
    output = shell_output("#{bin}/tsp --list=output 2>&1")
    %w[ip file hls srt rist].each do |str|
      assert_match "#{str}:", output
    end
    packet = shell_output("#{bin}/tsp --list=packet 2>&1")
    %w[fork tables analyze sdt timeshift nitscan].each do |str|
      assert_match "#{str}:", packet
    end
  end
end
