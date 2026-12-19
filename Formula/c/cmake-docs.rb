class CmakeDocs < Formula
  desc "Documentation for CMake"
  homepage "https://www.cmake.org/"
  url "https://github.com/Kitware/CMake/releases/download/v4.5.2/cmake-4.5.2.tar.gz"
  sha256 "643d30d1e939eaf827a9a8c4f1ec3ff67c2f6df9f8b90dc523f2c37eb545a2a7"
  license "BSD-3-Clause"
  head "https://gitlab.kitware.com/cmake/cmake.git", branch: "master"

  livecheck do
    formula "cmake"
  end

  bottle do
    manifest_sha256 "48ce9354c43347febf22edc6b34d5141b14563db83373f45af7b7521c3c2ae3a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ed219588b9e4f1df086e16567f5411ae764e3507272dab3b76eb596bca48fd04"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ed219588b9e4f1df086e16567f5411ae764e3507272dab3b76eb596bca48fd04"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ed219588b9e4f1df086e16567f5411ae764e3507272dab3b76eb596bca48fd04"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2c2d36d0734a9d7cd47fe4e3eb601261b84163937a3a3366933e6c81ced0e6cc"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "2c2d36d0734a9d7cd47fe4e3eb601261b84163937a3a3366933e6c81ced0e6cc"
  end

  depends_on "cmake" => :build
  depends_on "sphinx-doc" => :build

  deny_network_access!

  def install
    args = %w[
      -DCMAKE_DOC_DIR=share/doc/cmake
      -DCMAKE_MAN_DIR=share/man
      -DSPHINX_MAN=ON
      -DSPHINX_HTML=ON
    ]
    system "cmake", "-S", "Utilities/Sphinx", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    assert_path_exists share/"doc/cmake/html"
    assert_path_exists man
  end
end
