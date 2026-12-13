class Bibtexconv < Formula
  desc "BibTeX file converter"
  homepage "https://www.nntb.no/~dreibh/bibtexconv/"
  url "https://github.com/dreibh/bibtexconv/archive/refs/tags/bibtexconv-2.2.7.tar.gz"
  sha256 "54c8fd99ff8a94d65897b121862ddee29b70c9209b6857d45b763bbb3598f592"
  license "GPL-3.0-or-later"
  head "https://github.com/dreibh/bibtexconv.git", branch: "master"

  bottle do
    manifest_sha256 "92c856c0c2599b412d4c0cf6e2e6de697f1ebaaa4f80c41aad6e76780efd5001"
    sha256 cellar: :any, arm64_golden_gate: "4fa4bbb0f410fdc425c757b4bf21472bb8e8c3f848d02a7b376552be692cf5c6"
    sha256 cellar: :any, arm64_tahoe:       "610929b82638ad084240bfae304b57bccb11f14e277bcb4b8832e82fba583926"
    sha256 cellar: :any, arm64_sequoia:     "ae49482756b102fab4142b5a8f073cd858d5a29d7c60911477456dd6b6ef33a2"
    sha256 cellar: :any, arm64_linux:       "3196a6e30f657a380cb088426f50b5fee624b2aa0c1b1f2fd7fe4dcfb8aa2cf9"
    sha256 cellar: :any, x86_64_linux:      "c0b87593b941d3becceab17bb407a41add42513a97448c21c4d292db2e9917a2"
  end

  depends_on "bison" => :build
  depends_on "cmake" => :build
  depends_on "openssl@4"

  uses_from_macos "flex" => :build
  uses_from_macos "curl"

  on_macos do
    depends_on "llvm" => :build if DevelopmentTools.clang_build_version <= 1600
  end

  fails_with :clang do
    build 1600
  end

  deny_network_access!

  def install
    openssl_lib = dep("openssl").opt_lib
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args,
                    "-DCRYPTO_LIBRARY=#{openssl_lib}/#{shared_library("libcrypto")}"
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    cp "#{opt_share}/doc/bibtexconv/examples/ExampleReferences.bib", testpath

    system bin/"bibtexconv", testpath/"ExampleReferences.bib",
                             "--export-to-bibtex", "UpdatedReferences.bib",
                             "--check-urls", "--only-check-new-urls",
                             "--non-interactive"
  end
end
