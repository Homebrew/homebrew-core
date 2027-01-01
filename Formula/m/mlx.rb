class Mlx < Formula
  include Language::Python::Virtualenv

  desc "Array framework for Apple silicon"
  homepage "https://ml-explore.github.io/mlx/build/html/index.html"
  url "https://github.com/ml-explore/mlx/archive/refs/tags/v0.33.0.tar.gz"
  sha256 "b554c53c568487047f1bb69b00b06921d11678aec0a8b8069981293760ad9498"
  license all_of: [
    "MIT", # main license
    "Apache-2.0", # metal-cpp resource
  ]
  compatibility_version 9
  head "https://github.com/ml-explore/mlx.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "b549ab85b0c77a8b0419faa262addbedb6279f6ef6d1566c6f330985b7a0560a"
    sha256 cellar: :any, arm64_golden_gate: "378b70717678875ff7b99c2dbe2bea854883ce0a1c7e346ecf5e79c3e3cd38dd"
    sha256 cellar: :any, arm64_tahoe:       "dfd308a9ea1c50bbd9050c70ffd031b6ec3e4c094bf32438633e0370cb843d5f"
    sha256 cellar: :any, arm64_sequoia:     "3978255cd4ee17c9bcbf577809a14f03fa9866918f2031fe5adb32d2ca585969"
  end

  depends_on "cmake" => :build
  depends_on "fmt" => :build
  depends_on "nanobind" => :build
  depends_on "nlohmann-json" => :build
  depends_on "python-setuptools" => :build
  depends_on "robin-map" => :build
  depends_on xcode: ["15.0", :build] # for metal
  depends_on arch: :arm64
  depends_on macos: :sonoma
  depends_on "python@3.15"

  # https://github.com/ml-explore/mlx/blob/v#{version}/CMakeLists.txt
  # Included in not_a_binary_url_prefix_allowlist.json
  resource "metal-cpp" do
    url "https://developer.apple.com/metal/cpp/files/metal-cpp_26.zip"
    sha256 "4df3c078b9aadcb516212e9cb03004cbc5ce9a3e9c068fa3144d021db585a3a4"

    livecheck do
      url "https://raw.githubusercontent.com/ml-explore/mlx/refs/tags/v#{LATEST_VERSION}/CMakeLists.txt"
      regex(/metal-cpp[._-]v?(\d+(?:\.\d+)*)\.zip/i)
    end
  end

  # Update to GIT_TAG at https://github.com/ml-explore/mlx/blob/v#{version}/mlx/io/CMakeLists.txt
  resource "gguflib" do
    url "https://github.com/antirez/gguf-tools/archive/8fa6eb65236618e28fd7710a0fba565f7faa1848.tar.gz"
    version "8fa6eb65236618e28fd7710a0fba565f7faa1848"
    sha256 "9e30bc1eb82cc2231150d39ce37dcdd6f844d6994fba18da83fc537a487ba86f"

    livecheck do
      url "https://raw.githubusercontent.com/ml-explore/mlx/refs/tags/v#{LATEST_VERSION}/mlx/io/CMakeLists.txt"
      regex(/GIT_TAG\s+(\h{40})/i)
    end
  end

  deny_network_access!

  def install
    ENV.append_to_cflags "-I#{formula_opt_include("nlohmann-json")}/nlohmann"
    (buildpath/"gguflib").install resource("gguflib")
    (buildpath/"metal_cpp").install resource("metal-cpp")

    mlx_python_dir = prefix/Language::Python.site_packages(python3)/"mlx"

    # We bypass brew's dependency provider to set `FETCHCONTENT_TRY_FIND_PACKAGE_MODE`
    # which redirects FetchContent_Declare() to find_package() and helps find our `fmt`.
    # To re-block fetches, we use the not-recommended `FETCHCONTENT_FULLY_DISCONNECTED`.
    args = %W[
      -DUSE_SYSTEM_FMT=ON
      -DHOMEBREW_ALLOW_FETCHCONTENT=ON
      -DFETCHCONTENT_FULLY_DISCONNECTED=ON
      -DCMAKE_MODULE_LINKER_FLAGS=-Wl,-rpath,#{rpath(source: mlx_python_dir)},-rpath,#{lib}
      -DCMAKE_INSTALL_RPATH=#{rpath}
      -DFETCHCONTENT_TRY_FIND_PACKAGE_MODE=ALWAYS
      -DFETCHCONTENT_SOURCE_DIR_GGUFLIB=#{buildpath}/gguflib
      -DFETCHCONTENT_SOURCE_DIR_METAL_CPP=#{buildpath}/metal_cpp
    ]

    ENV["CMAKE_ARGS"] = (args + std_cmake_args).join(" ")
    ENV[build.head? ? "DEV_RELEASE" : "PYPI_RELEASE"] = "1"
    ENV["MACOSX_DEPLOYMENT_TARGET"] = MacOS.version.to_s

    system python3, "-m", "pip", "install", *std_pip_args, "."
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <cassert>

      #include <mlx/mlx.h>

      int main() {
        mlx::core::array x({1.0f, 2.0f, 3.0f, 4.0f}, {2, 2});
        mlx::core::array y = mlx::core::ones({2, 2});
        mlx::core::array z = mlx::core::add(x, y);
        mlx::core::eval(z);
        assert(z.dtype() == mlx::core::float32);
        assert(z.shape(0) == 2);
        assert(z.shape(1) == 2);
        assert(z.data<float>()[0] == 2.0f);
        assert(z.data<float>()[1] == 3.0f);
        assert(z.data<float>()[2] == 4.0f);
        assert(z.data<float>()[3] == 5.0f);
      }
    CPP
    system ENV.cxx, "test.cpp", "-std=c++17",
                    "-I#{include}", "-L#{lib}", "-lmlx",
                    "-o", "test"
    system "./test"

    (testpath/"test.py").write <<~PYTHON
      import mlx.core as mx
      x = mx.array(0.0)
      assert mx.allclose(mx.cos(x), mx.array(1.0))
    PYTHON
    system python3, "test.py"
  end
end
