class Libtrng < Formula
  desc "Tina's Random Number Generator Library"
  homepage "https://www.numbercrunch.de/trng/"
  url "https://github.com/rabauke/trng4/archive/refs/tags/v4.29.tar.gz"
  sha256 "ded3d63df471214592fde6df65d864b87b544d7bf169d603fd58b0965ca519c3"
  license "BSD-3-Clause"
  head "https://github.com/rabauke/trng4.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "4173769e51ccdc37f9fa43dba7c28877031ff41c11089ea6b9364607897732e2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9ad8eb3f19c8dc29bb9f758860cb7e80df00e4f915768f957008f7c17c23bf8b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e225e9dbdb674b7df89e1ee91b37c53425cac70c1e0ae56f596fdb3829376023"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e1314b8790c896a73804ff2ef2f5d8fc88f43b2c69155474775ce7a9ef539d25"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9fbedc37f1f62bc49ba4b0b6150a117a35dee8555d50d91edb51d581eeb54caa"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "3ed618a26d9bfffd279f08053d46b640de2dc79c616c0296d31a5be6cc19d18a"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    args = %w[
      -DTRNG_ENABLE_TESTS=OFF
      -DTRNG_ENABLE_EXAMPLES=OFF
    ]
    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <trng/yarn2.hpp>
      #include <trng/normal_dist.hpp>
      int main()
      {
        trng::yarn2 R;
        trng::normal_dist<> normal(6.0, 2.0);
        (void)normal(R);
        return 0;
      }
    CPP
    system ENV.cxx, "test.cpp", "-o", "test", "-I#{include}", "-L#{lib}", "-ltrng4"
    system "./test"
  end
end
