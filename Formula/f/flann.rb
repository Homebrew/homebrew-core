class Flann < Formula
  desc "Fast Library for Approximate Nearest Neighbors"
  homepage "https://github.com/flann-lib/flann"
  url "https://github.com/flann-lib/flann/archive/refs/tags/1.9.2.tar.gz"
  sha256 "e26829bb0017f317d9cc45ab83ddcb8b16d75ada1ae07157006c1e7d601c8824"
  license "BSD-3-Clause"
  revision 5
  compatibility_version 1

  bottle do
    manifest_sha256 "fa900c7fc35d3758df8d3f2f08df78a506fafcb0e32068ca4ba7cf60446a30b3"
    sha256 cellar: :any, arm64_golden_gate: "a6010f926f944c173393f1806618130cd35c21b342cb3b4ed5eef9126d8ab73c"
    sha256 cellar: :any, arm64_tahoe:       "333fef53dad9608f9f03265109b08f58ff9abe2eb41f69ad702567b394d9d9c1"
    sha256 cellar: :any, arm64_sequoia:     "44febed573f546a65bab8fe5afd535ded61ee4ae3cb5174bdc8d59e105936d6e"
    sha256 cellar: :any, arm64_linux:       "365a873ba7f98d94dd4c4beb4bbd2bfc4bda8149cd3bfd7dd9eead622c8b1b67"
    sha256 cellar: :any, x86_64_linux:      "69c90eb9651a5ad898d6361df08bce1e0f1bd153dccd6b9f50c71fab356d801c"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "hdf5"
  depends_on "lz4"

  resource "homebrew-dataset", :test do
    url "https://github.com/flann-lib/flann/files/6518483/dataset.zip"
    sha256 "169442be3e9d8c862eb6ae4566306c31ff18406303d87b4d101f367bc5d17afa"
  end

  allow_network_access! :test

  def install
    # Fix a CMake list separator (";") in the `Libs` line of `flann.pc`.
    # Upstream is inactive: https://github.com/flann-lib/flann/pull/480
    inreplace "cmake/flann.pc.in", "@LZ4_STATIC_LDFLAGS@", "-L#{formula_opt_lib("lz4")} -llz4"

    args = %W[
      -DBUILD_PYTHON_BINDINGS=OFF
      -DBUILD_MATLAB_BINDINGS=OFF
      -DCMAKE_INSTALL_RPATH=#{rpath}
    ]
    # Workaround to build with CMake 4
    args << "-DCMAKE_POLICY_VERSION_MINIMUM=3.5"
    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    testpath.install resource("homebrew-dataset")

    system bin/"flann_example_c"
    system bin/"flann_example_cpp"
  end
end
