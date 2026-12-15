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
    rebuild 1
    manifest_sha256 "067aa81d7bfa265313fd303d77faf36a71f06657935d663be13accea757755d2"
    sha256 cellar: :any, arm64_golden_gate: "6e827b0205e7b212136d10bca83a58b2817042799132820b9d309deb3290c781"
    sha256 cellar: :any, arm64_tahoe:       "b4337910a518908f8f2eb91427cb5e1b9880f355ae744ccaa80de78e9735fda1"
    sha256 cellar: :any, arm64_sequoia:     "8f19fd6167bb496f402aa0cd7df4e683f155b80e52785ec473eb377b9665b7bf"
    sha256 cellar: :any, arm64_linux:       "f1a727b93ffa3a1c4164f9cd1254afe7f8231702a67022197318554d445b991c"
    sha256 cellar: :any, x86_64_linux:      "46e5646aca85d514f3ff60cb782aff7f8777682aa2fd661d2cd595d637bd9e62"
  end

  depends_on "asciidoctor" => :build
  depends_on "dos2unix" => :build
  depends_on "openjdk" => :build
  depends_on "qpdf" => :build
  depends_on "curl"
  depends_on "librist"
  depends_on "libvatek"
  depends_on "openssl@4"
  depends_on "srt"
  depends_on "zlib-ng-compat"

  uses_from_macos "python" => :build
  uses_from_macos "libedit"
  uses_from_macos "pcsc-lite"

  on_macos do
    depends_on "gnu-sed" => :build
    depends_on "llvm" => :build if DevelopmentTools.clang_build_version <= 1599
    depends_on "make" => :build # needs make 4+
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
