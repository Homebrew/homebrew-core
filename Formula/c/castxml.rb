class Castxml < Formula
  desc "C-family Abstract Syntax Tree XML Output"
  homepage "https://github.com/CastXML/CastXML"
  url "https://github.com/CastXML/CastXML/archive/refs/tags/v0.9.1.tar.gz"
  sha256 "fbc9ed3e77563ca2e2980526dab0bd846406d0fbd533cfe8c024fe668f2d3cb2"
  license "Apache-2.0"
  head "https://github.com/CastXML/castxml.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "d7bf171cbd5bf0b037c58a10cdd658a4192aeb4c337219077279233c8bab9626"
    sha256 cellar: :any, arm64_golden_gate: "af53d37ec31993e0df3bef374af8dd14a44a292ea026fc0ce846cb407b9a219a"
    sha256 cellar: :any, arm64_tahoe:       "32eb021b39e8bd65b29ba0a571d6e196b095f5579c5400478e736d31a44dc2c2"
    sha256 cellar: :any, arm64_sequoia:     "494bdbddcdebbc8cbf8791aecbd8d7af381a1ce988177239aec6f1a546b1f1cd"
    sha256 cellar: :any, arm64_linux:       "cd93cb374422f28d41f7878342c8e8f836a3d8e66036bdd0a685ab85e739efd6"
    sha256 cellar: :any, x86_64_linux:      "15b62038965d7303f340c8004af2b9edd97a914db39c11ff940343c065962c7e"
  end

  depends_on "cmake" => :build
  depends_on "llvm"

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      int main() {
        return 0;
      }
    CPP
    system bin/"castxml", "-c", "-x", "c++", "--castxml-cc-gnu", ENV.cxx,
                          "--castxml-gccxml", "-o", "test.xml", "test.cpp"
  end
end
