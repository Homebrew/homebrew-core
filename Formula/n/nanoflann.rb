class Nanoflann < Formula
  desc "Header-only library for Nearest Neighbor search with KD-trees"
  homepage "https://github.com/jlblancoc/nanoflann"
  url "https://github.com/jlblancoc/nanoflann/archive/refs/tags/2.1.0.tar.gz"
  sha256 "a2d6950550ee184b751dcf45c53dd2f4343b603a917450ff8bf5a8de1b268c13"
  license "BSD-2-Clause"
  compatibility_version 1
  head "https://github.com/jlblancoc/nanoflann.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "2ba68949641d8e9be3f092d063e5b4a43c81d5d525828601c257053d718a1602"
    sha256 cellar: :any_skip_relocation, all: "22a9f9d04c692124dfb19783c04ceb510c51d9e97930a1e2df3dd0f8625df459"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", "-DNANOFLANN_BUILD_EXAMPLES=OFF", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <nanoflann.hpp>
      int main() {
        nanoflann::KNNResultSet<size_t> resultSet(1);
        return 0;
      }
    CPP
    system ENV.cxx, "test.cpp", "-o", "test", "-std=c++11"
    system "./test"
  end
end
