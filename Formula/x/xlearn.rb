class Xlearn < Formula
  desc "High performance, easy-to-use, and scalable machine learning package"
  homepage "https://xlearn-doc.readthedocs.io/en/latest/index.html"
  url "https://github.com/aksnzhy/xlearn/archive/refs/tags/v0.4.4.tar.gz"
  sha256 "7b0e9db901c0e6feda4dfb793748ec959b2b56188fc2a80de5983c37e2b9f7d2"
  license "Apache-2.0"

  bottle do
    rebuild 2
    manifest_sha256 "b89990003b3481de237db52521fd6b43f4fce8d55e58f2c65a0ea230c5c22d94"
    sha256 cellar: :any, x86_64_linux: "8f82992d0fe82afbf692b54a4297d93335153ae1f308ee789f33b8f148641534"
  end

  depends_on "cmake" => :build
  depends_on arch: :x86_64 # https://github.com/aksnzhy/xlearn/issues/354

  on_macos do
    # Can be undeprecated if upstream decides to support arm64 macOS
    # https://docs.brew.sh/Support-Tiers#future-macos-support
    deprecate! date: "2025-09-25", because: :unsupported
    disable! date: "2026-09-25", because: :unsupported
  end

  deny_network_access!

  def install
    inreplace "CMakeLists.txt", "set(CMAKE_INSTALL_PREFIX \"xLearn\")", ""

    system "cmake", "-S", ".", "-B", "build",
                    "-DCMAKE_MACOSX_RPATH=TRUE",
                    "-DCMAKE_POLICY_VERSION_MINIMUM=3.5",
                    *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    bin.install "build/xlearn_train"
    bin.install "build/xlearn_predict"
    lib.install "build/lib/#{shared_library("libxlearn_api")}"

    pkgshare.install "demo"
  end

  test do
    cp_r (pkgshare/"demo/classification/criteo_ctr/small_train.txt"), testpath
    system bin/"xlearn_train", "small_train.txt"
  end
end
