class Iccdev < Formula
  desc "Developer tools for interacting with and manipulating ICC profiles"
  homepage "https://github.com/InternationalColorConsortium/iccDEV"
  url "https://github.com/InternationalColorConsortium/iccDEV/archive/refs/tags/v2.4.2.6.tar.gz"
  sha256 "78b05fe86a3bdf2dbacf9453a20f81e9ccac8f278d767a6e3e38efbbe8a4bb1e"
  license "BSD-3-Clause"
  revision 1

  # Skip `wasm-` tags
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "12cee25a9fcf5c28459d94de682dfe9d241e7577d030e518daef7bea1e5ee899"
    sha256 cellar: :any, arm64_golden_gate: "0c3e5ea801d3708720d2e5b059d6396b7c33dcbdd231dc3e7e8c1d7815faef51"
    sha256 cellar: :any, arm64_tahoe:       "3eb4da64c7e2d4bb46c3d98de45dd3adf5eafdbd0c72fedd9ec327f24a9db022"
    sha256 cellar: :any, arm64_sequoia:     "97a8e1224c02969886528a476853d61f9cb600e6e8d683d5ba1abb77c30eae56"
    sha256 cellar: :any, arm64_linux:       "749bce4b5df9b5e5a18b68cf73e9508e3e02d7984740d0bac4243b75df7c9996"
    sha256 cellar: :any, x86_64_linux:      "dbca7b36aeedf299fa435afd4b534f1530d4c731ecda4b2464a671fbc2f4b16c"
  end

  depends_on "cmake" => :build
  depends_on "nlohmann-json" => :build
  depends_on "jpeg-turbo"
  depends_on "libpng"
  depends_on "libtiff"
  depends_on "wxwidgets"

  uses_from_macos "libxml2"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    args = %W[
      -DCMAKE_INSTALL_RPATH=#{rpath}
    ]

    system "cmake", "-S", "Build/Cmake", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    pkgshare.install "Testing/Calc/CameraModel.xml"
  end

  test do
    system bin/"iccFromXml", pkgshare/"CameraModel.xml", "output.icc"
    assert_path_exists testpath/"output.icc"

    system bin/"iccToXml", "output.icc", "output.xml"
    assert_path_exists testpath/"output.xml"
  end
end
