class Armadillo < Formula
  desc "C++ linear algebra library"
  homepage "https://arma.sourceforge.net/"
  url "https://downloads.sourceforge.net/project/arma/armadillo-15.8.1.tar.xz"
  sha256 "16f3248cb9c6479ee99e0e7e8e50a1b2f9597b1a0a7190861a7552b8516263a2"
  license "Apache-2.0"
  compatibility_version 1

  livecheck do
    url :stable
    regex(%r{url=.*?/armadillo[._-]v?(\d+(?:\.\d+)+)\.t}i)
  end

  bottle do
    manifest_sha256 "fbe9b0608351ec59e827fc1d825d1e07db215d315c8a61f58756dd7fb95fe1b4"
    sha256 cellar: :any, arm64_golden_gate: "528dba9cd7758b07e640e1e6ac8b0283c0b7e636986ed2dcc2ce2fda114a9043"
    sha256 cellar: :any, arm64_tahoe:       "51faea78fa88e051cc0086748e7cc07c8ddc38211653c1ac833f8e879389674b"
    sha256 cellar: :any, arm64_sequoia:     "afe5d772e788f3f32c74d62086307ba13b153c508ae087431958876d61cd0cb6"
    sha256 cellar: :any, arm64_linux:       "01b665b25916b82dffff5802053d86464e6c1d95ca3f375082e689f46e3abc02"
    sha256 cellar: :any, x86_64_linux:      "c7255fcc90fcbb72f341591ff40517a2db9d96c64903a4975120a962b81c78e5"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "arpack"
  depends_on "openblas"

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", "-DALLOW_OPENBLAS_MACOS=ON", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <iostream>
      #include <armadillo>

      int main(int argc, char** argv) {
        std::cout << arma::arma_version::as_string() << std::endl;
      }
    CPP
    system ENV.cxx, "-std=c++14", "test.cpp", "-I#{include}", "-L#{lib}", "-larmadillo", "-o", "test"
    assert_equal version.to_s.to_i, shell_output("./test").to_i
  end
end
