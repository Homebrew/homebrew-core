class Manifold < Formula
  desc "Geometry library for topological robustness"
  homepage "https://github.com/elalish/manifold"
  url "https://github.com/elalish/manifold/releases/download/v4.0.0/manifold-4.0.0.tar.gz"
  sha256 "97d9086a644211ae4baca6e4e4fd48ad4aea0450c8e704f058a98b6350457da2"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "b5bcee11b9234d424d77431e3ce11afb44fbbdb12a2a94be2a31ab5e7d4aaff3"
    sha256 cellar: :any, arm64_golden_gate: "d16f1c8c82abcd82de1147c6d281b84c3948ce9567ab437952fd7ded873f7adc"
    sha256 cellar: :any, arm64_tahoe:       "209132c1dbda4cd5b0c0b44192879ea0b4ff947fbeacc6a6b2837974073bc3e8"
    sha256 cellar: :any, arm64_sequoia:     "9c96f565e50e16844dbc1bae38fa771a0319767475c66e293dd7f14b89607136"
    sha256 cellar: :any, arm64_linux:       "5632a1a10aa8c31110f348c138a03f6e34bf4f80b2fbc5752029dd762b175fe5"
    sha256 cellar: :any, x86_64_linux:      "0c3a073e9f21eb2486f4a15dd4cb982ee477c1ebf60e05d2b1c23176035143c0"
  end

  depends_on "cmake" => :build
  depends_on "clipper2"
  depends_on "tbb"

  deny_network_access!

  def install
    args = %w[
      -DMANIFOLD_DOWNLOADS=OFF
      -DMANIFOLD_PAR=ON
      -DMANIFOLD_TEST=OFF
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    pkgshare.install "extras/large_scene_test.cpp"
  end

  test do
    system ENV.cxx, pkgshare/"large_scene_test.cpp",
                    "-std=c++17", "-I#{include}", "-L#{lib}", "-lmanifold",
                    "-o", "test"
    assert_match "nTri = 91814", shell_output("./test")
  end
end
