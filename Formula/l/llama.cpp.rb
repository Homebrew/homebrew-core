class LlamaCpp < Formula
  desc "LLM inference in C/C++"
  homepage "https://llama.app"
  # CMake uses Git to generate version information.
  url "https://github.com/ggml-org/llama.cpp.git",
      tag:      "v1.3.0",
      revision: "f1abd29bce8675f9c57a8d970e8a520b37f87b2a"
  license "MIT"
  version_scheme 1
  compatibility_version 2
  head "https://github.com/ggml-org/llama.cpp.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "9bdcfd0555cc56594bebea49df7da741cd94a63f30c3a83b8c76d5d1c77a2d6d"
    sha256 cellar: :any, arm64_golden_gate: "1b77e2804ab678f0f4d1dbae5ce1bd392d165e27b857eacbe81ca3621d0ed6eb"
    sha256 cellar: :any, arm64_tahoe:       "933774d8ede83b900f9003e6a540b18a0bda8c89a7d4e02ba2aff55ada9ae565"
    sha256 cellar: :any, arm64_sequoia:     "1942abbd9863e504a4554f73fa1593932baecb54116f14705813946823d0fa63"
    sha256 cellar: :any, arm64_linux:       "696bfb212db8a2ef99e5b6947f78541bf5f7b75b9b4dc1cc389022345c151a65"
    sha256 cellar: :any, x86_64_linux:      "8b5c7e140928a8bf596f36a6a3bad55c8fe22827392ef144a388c22ea7968bc7"
  end

  depends_on "cmake" => [:build, :test]
  depends_on "node" => :build
  depends_on "ggml"
  depends_on "openssl@4"

  # `test do` block downloads a model from Hugging Face
  allow_network_access! :test

  def fetch
    cd "ui/apps/chat" do
      system "npm", "install", *std_npm_args(prefix: false)
    end
  end

  def install
    odie("we do not want to bundle ggml") if deps.none? { |f| f.name == "ggml" }
    args = %W[
      -DBUILD_SHARED_LIBS=ON
      -DCMAKE_INSTALL_RPATH=#{rpath}
      -DLLAMA_ALL_WARNINGS=OFF
      -DLLAMA_BUILD_TESTS=OFF
      -DLLAMA_OPENSSL=ON
      -DLLAMA_USE_SYSTEM_GGML=ON
      -DLLAMA_BUILD_UI=ON
      -DLLAMA_USE_PREBUILT_UI=OFF
    ]
    args << "-DLLAMA_BUILD_IS_DEV=OFF" if build.stable?

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
    pkgshare.install "examples/test-cmake/test-cmake.cpp"
  end

  test do
    (testpath/"CMakeLists.txt").write <<~CMAKE
      cmake_minimum_required(VERSION 4.0)
      project(test LANGUAGES CXX)
      set(CMAKE_CXX_STANDARD 17)
      find_package(llama REQUIRED)
      add_executable(test-cmake #{pkgshare}/test-cmake.cpp)
      target_link_libraries(test-cmake PRIVATE llama)
    CMAKE

    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "./build/test-cmake"

    assert_match "Available commands", shell_output("#{bin}/llama 2>&1")

    # The test below is flaky on slower hardware.
    return if OS.mac? && Hardware::CPU.intel? && MacOS.version <= :monterey

    system bin/"llama-completion", "--hf-repo", "ggml-org/tiny-llamas",
                                   "-m", "stories260K.gguf",
                                   "-n", "400", "-p", "I", "-ngl", "0"
  end
end
