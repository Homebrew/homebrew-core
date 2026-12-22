class Castxml < Formula
  desc "C-family Abstract Syntax Tree XML Output"
  homepage "https://github.com/CastXML/CastXML"
  url "https://github.com/CastXML/CastXML/archive/refs/tags/v0.9.0.tar.gz"
  sha256 "14ccfdde18b0714d86e970a89761341eb2b3f5b5283d67272d268e781a8e0bfa"
  license "Apache-2.0"
  head "https://github.com/CastXML/castxml.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "6f4b4c3c57817bec116a2834409b23ba747ea211e949dbf481c4ad6d82cb2861"
    sha256 cellar: :any, arm64_golden_gate: "096884b0ed9fe3bedc2c78f869f998838b33c5f31cea3c0d112d3922d131489d"
    sha256 cellar: :any, arm64_tahoe:       "2058c5e63235a12b2860be511e0164a89329c2d882e21569408d99e7450010a0"
    sha256 cellar: :any, arm64_sequoia:     "37118fa0047b3dd3493dba34af9dffe2680a154a5ffefa623e7a403f9089f843"
    sha256 cellar: :any, arm64_linux:       "562d217f998dacb4c2a402a0469b382b84e44874dcc012e88f134a4d23eb2891"
    sha256 cellar: :any, x86_64_linux:      "e401bdaa4ad847ade6056aea7b24210cdfa1254092ecea3b56ee124e6fe6faad"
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
