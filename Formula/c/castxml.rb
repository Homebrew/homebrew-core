class Castxml < Formula
  desc "C-family Abstract Syntax Tree XML Output"
  homepage "https://github.com/CastXML/CastXML"
  url "https://github.com/CastXML/CastXML/archive/refs/tags/v0.9.2.tar.gz"
  sha256 "0519eca3c73c2abf174e967d27811f1a19e8cac535edf628617860b84020be13"
  license "Apache-2.0"
  head "https://github.com/CastXML/castxml.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "3cdf4f626bed1c5b9c1cb61a7102b75b1f5f41937a71905679561453657ffcfe"
    sha256 cellar: :any, arm64_golden_gate: "7415510325bcfe7e1fb1b7d4d4fe4fa19e119056ab12dc3fdee59092b7e89d3c"
    sha256 cellar: :any, arm64_tahoe:       "884cf28ccd25f0e99b2b6de4fbe833ffc7a27efcd8557432055aaa548d2a832d"
    sha256 cellar: :any, arm64_sequoia:     "832a2dc2bbfaa8a5576374e813db6ea161da50d4023916cb0a80f0cf6533bbdb"
    sha256 cellar: :any, arm64_linux:       "cf1de0bcd116ba755e004791c59fff740599226fb1b97c5b83af0f83b83f1218"
    sha256 cellar: :any, x86_64_linux:      "d1f34009e048e34951b7c92255560cf879ba7db8015cb9a721cb5c56d53ace42"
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
