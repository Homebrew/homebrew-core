class BehaviortreeCpp < Formula
  desc "Behavior Trees Library in C++"
  homepage "https://www.behaviortree.dev/"
  url "https://github.com/BehaviorTree/BehaviorTree.CPP/archive/refs/tags/4.11.2.tar.gz"
  sha256 "f7859d7352fb3d9f587c9949f9292da638263a7bd4319404f74bd4bbb2bbd543"
  license "MIT"

  bottle do
    manifest_sha256 "6f07f613ed9add1491eb2f8f2d289f77ffadf3e9b8808226e59beafc3c36b7c6"
    sha256 cellar: :any, arm64_golden_gate: "428cfb3c780a8f07953d1abd9ebd72bb7565fa755bf68164d2bd59d4489e6e18"
    sha256 cellar: :any, arm64_tahoe:       "a023b4d7dd9320a08c1f7d44123eb6904b1a2ef75003f598b25fa96da442b1ec"
    sha256 cellar: :any, arm64_sequoia:     "758ab754928307d96462c83dba576a3a4b026b5277b478a8d4c8cea15753aeab"
    sha256 cellar: :any, arm64_linux:       "2c537004db382f73924d7c995bb596dd9acd529a359442e3ea9c94ce0cdb4992"
    sha256 cellar: :any, x86_64_linux:      "29302930e474e813ea39198a0b252c1d092b2115d0c82dec5cffc7e1dce9a5c2"
  end

  depends_on "cmake" => :build
  depends_on "cppzmq"
  depends_on "zeromq"

  uses_from_macos "sqlite"

  deny_network_access!

  def install
    args = %W[
      -DCMAKE_INSTALL_RPATH=#{rpath}
      -DBTCPP_UNIT_TESTS=OFF
      -DBTCPP_EXAMPLES=OFF
    ]
    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
    pkgshare.install "examples"
  end

  test do
    cp pkgshare/"examples/t03_generic_ports.cpp", testpath/"test.cpp"
    system ENV.cxx, "-std=c++17", "test.cpp", "-L#{lib}", "-lbehaviortree_cpp", "-o", "test"
    assert_match "Target positions: [ -1.0, 3.0 ]", shell_output("./test")
  end
end
