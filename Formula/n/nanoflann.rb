class Nanoflann < Formula
  desc "Header-only library for Nearest Neighbor search with KD-trees"
  homepage "https://github.com/jlblancoc/nanoflann"
  url "https://github.com/jlblancoc/nanoflann/archive/refs/tags/2.1.1.tar.gz"
  sha256 "f4e2a6a7ec7d5deb216523247261f996dbd2257950ae518fc52ff65604a9d77d"
  license "BSD-2-Clause"
  compatibility_version 1
  head "https://github.com/jlblancoc/nanoflann.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "37577766945257ea0ef9495e75e5499c9bb9f5bd82999795d44bf74904dbb7f4"
    sha256 cellar: :any_skip_relocation, all: "9f301c4944629fd199aad2ea3a8cb3abad4f637e7006088c048d71da31ca59b4"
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
