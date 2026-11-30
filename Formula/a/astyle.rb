class Astyle < Formula
  desc "Source code beautifier for C, C++, C#, and Java"
  homepage "https://astyle.sourceforge.net/"
  url "https://downloads.sourceforge.net/project/astyle/astyle/astyle%203.6/astyle-3.6.29.tar.bz2"
  sha256 "7330b1277aaf46cafe0df7d3bf06c2a5a93adcae9db4dc3f97c9c0c9751930ae"
  license "MIT"
  compatibility_version 1
  head "https://svn.code.sf.net/p/astyle/code/trunk/AStyle"

  livecheck do
    url :stable
    regex(%r{url=.*?/astyle[._-]v?(\d+(?:\.\d+)+)(?:[._-]linux)?\.t}i)
  end

  bottle do
    manifest_sha256 "746a4596c3426f743fca6d64f8b5b7bd4157f542b638d4a82574cccf8dbdfd2a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4dbef0b0d99497060a7c590cacfe9cf19073c4c3db66b4c0c21b1df21e3a68f9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "96dfcecb80abb174b063ea50fc81d6dc0961440ac07aee02acf1d9a644c72088"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "321b9aa1f37ba1c1ca718742ed8fea08dddea159025d327b98fb98e2513d989f"
    sha256 cellar: :any,                 arm64_linux:       "4152110b76072cc716ea6cd7e15c56dc35d9604674d7b54e8030c7c401fa8598"
    sha256 cellar: :any,                 x86_64_linux:      "b96f3abfcc3afe0c00ec3a423ed4744e211afffc81e67b36a7ac59afcefdd72a"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
    man1.install "man/astyle.1"
  end

  test do
    (testpath/"test.c").write("int main(){return 0;}\n")
    system bin/"astyle", "--style=gnu", "--indent=spaces=4",
           "--lineend=linux", testpath/"test.c"
    assert_equal File.read("test.c"), <<~C
      int main()
      {
          return 0;
      }
    C
  end
end
