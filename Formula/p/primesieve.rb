class Primesieve < Formula
  desc "Fast C/C++ prime number generator"
  homepage "https://github.com/kimwalisch/primesieve"
  url "https://github.com/kimwalisch/primesieve/archive/refs/tags/v13.0.tar.gz"
  sha256 "e671f2925cc30efbdee3849bb6a8dacfe6b3402955e307577590091f7dbf811d"
  license "BSD-2-Clause"
  compatibility_version 2

  bottle do
    manifest_sha256 "f9c6b0593707c4b9e8b5439b3f76e15b2f7ab7655d523c1df64701650148ac6d"
    sha256 cellar: :any, arm64_golden_gate: "568b8b201f618ff7ee7c14a2ec6647de7800662fbaa75677d1c35ff8b669e72e"
    sha256 cellar: :any, arm64_tahoe:       "236ee70bb28d394f9711a98211a42d3060f7c109b5ed46e454f37871eada7780"
    sha256 cellar: :any, arm64_sequoia:     "f3afacfa981699c34f1bd2840bc0e382422b12ca339f0c5185e12fbe40d6cc76"
    sha256 cellar: :any, arm64_linux:       "e01c2ccda8877e9b959de35d3cce99c30ac04a024214c91c943e61255f1aea78"
    sha256 cellar: :any, x86_64_linux:      "f32ba13622bb933aea91dccfce16d1757248d7cb3b1c80b9f20ee0a40e3f4f29"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", "-DCMAKE_INSTALL_RPATH=#{rpath}", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    system bin/"primesieve", "100", "--count", "--print"
  end
end
