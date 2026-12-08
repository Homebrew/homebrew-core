class Bibtexconv < Formula
  desc "BibTeX file converter"
  homepage "https://www.nntb.no/~dreibh/bibtexconv/"
  url "https://github.com/dreibh/bibtexconv/archive/refs/tags/bibtexconv-2.2.6.tar.gz"
  sha256 "dcedefd1c8accc8614b1f7ecae584dfeaf81c4e51c0f52e6fb3f744b99b4a9a0"
  license "GPL-3.0-or-later"
  head "https://github.com/dreibh/bibtexconv.git", branch: "master"

  bottle do
    manifest_sha256 "e75abcbfdbd2ed5d599ff293a2de0fa97bc5530baba427b580e189a569488b65"
    sha256 cellar: :any, arm64_golden_gate: "eb533124fe0201f4d3737d008ce0b8349d9169c5cb76e5289341b46f390fb240"
    sha256 cellar: :any, arm64_tahoe:       "00fc44e8bbf97beef89cba1ce804dd308843728d60a1b73951f040bd66fb4f10"
    sha256 cellar: :any, arm64_sequoia:     "d59b053805324e7d8e030fef5c749dba5172576d1063cbd6290076a9c4058fc1"
    sha256 cellar: :any, arm64_linux:       "f37f0caf2153941ec29d04bcc6f3b8f57dbb6f9d9efe666b724f7e00544907cd"
    sha256 cellar: :any, x86_64_linux:      "59a2e60f5580d72b4a46b7e1ec6abcaa344181df5df77fa2b7fd423e8887fcf5"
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
