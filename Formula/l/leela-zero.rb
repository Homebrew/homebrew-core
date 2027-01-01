class LeelaZero < Formula
  desc "Neural Network Go engine with no human-provided knowledge"
  homepage "https://zero.sjeng.org/"
  # pull from git tag to get submodules
  url "https://github.com/leela-zero/leela-zero.git",
      tag:      "v0.17",
      revision: "3f297889563bcbec671982c655996ccff63fa253"
  license "GPL-3.0-or-later"
  revision 14

  bottle do
    manifest_sha256 "8ff96ff6282198528af31eef952735a4158250c14dbd1aaa222a0b3df6d76053"
    sha256 cellar: :any, arm64_golden_gate: "0fbc4d92f2dc6f6266f1b34a2bc7c73f4418781ab65f047af6921e71f219fbe3"
    sha256 cellar: :any, arm64_tahoe:       "ceb3f5318e1f847c0fa29a8e36be6dcc9b7833c412b283862f2d44637e40cad5"
    sha256 cellar: :any, arm64_sequoia:     "2552b62f91c0a13b26647806ca9d0dd5169547008a067ee490d5b2c24738f493"
    sha256 cellar: :any, arm64_linux:       "d75ced905401bfb74bd16c1a4ea63649ff59d8070782ec387a9ebea94d421eca"
    sha256 cellar: :any, x86_64_linux:      "e6ebe74e44c7cc8789aaf9cc5be21ca088a8887c6e2656b4b250e6cce155000e"
  end

  depends_on "cmake" => :build
  depends_on "boost"

  on_linux do
    depends_on "opencl-headers" => :build
    depends_on "opencl-icd-loader"
    depends_on "pocl"
    depends_on "zlib-ng-compat"
  end

  resource "network" do
    url "https://leela.online-go.com/networks/00ff08ebcdc92a2554aaae815fbf5d91e8d76b9edfe82c9999427806e30eae77.gz", using: :nounzip
    sha256 "5302f23818c23e1961dff986ba00f5df5c58dc9c780ed74173402d58fdb6349c"
  end

  deny_network_access!

  def install
    # Workaround as upstream targets C++14 for older distros but Boost.Spirit 1.88.0 needs C++17 std::optional
    # https://github.com/leela-zero/leela-zero/blob/next/CONTRIBUTING.md#upgrading-dependencies
    inreplace "CMakeLists.txt", "set(CMAKE_CXX_STANDARD 14)", "set(CMAKE_CXX_STANDARD 17)"
    ENV.append "CXXFLAGS", "-D_LIBCPP_ENABLE_CXX17_REMOVED_UNARY_BINARY_FUNCTION" if ENV.compiler == :clang

    system "cmake", "-S", ".", "-B", "build", "-DCMAKE_POLICY_VERSION_MINIMUM=3.5", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
    pkgshare.install resource("network")
  end

  test do
    system bin/"leelaz", "--help"
    assert_match(/^= [A-T][0-9]+$/,
      pipe_output("#{bin}/leelaz --cpu-only --gtp -w #{pkgshare}/*.gz", "genmove b\n", 0))
  end
end
