class SimpleAmqpClient < Formula
  desc "C++ interface to rabbitmq-c"
  homepage "https://github.com/alanxz/SimpleAmqpClient"
  license "MIT"
  revision 15
  head "https://github.com/alanxz/SimpleAmqpClient.git", branch: "master"

  stable do
    url "https://github.com/alanxz/SimpleAmqpClient/archive/refs/tags/v2.5.1.tar.gz"
    sha256 "057c56b29390ec7659de1527f9ccbadb602e3e73048de79594521b3141ab586d"

    # Allow overriding hard-coded CMAKE_CXX_STANDARD
    patch do
      url "https://github.com/alanxz/SimpleAmqpClient/commit/d271adb8a795e6aa98c09507b3401fc4d8ab21c1.patch?full_index=1"
      sha256 "a5d7a26765023728b13fd98e57bf02d4bb9b0fbeb395dd27469c31bcdfb37d14"
      type :backport
      resolves "https://github.com/alanxz/SimpleAmqpClient/commit/d271adb8a795e6aa98c09507b3401fc4d8ab21c1"
    end

    # Fix build with Boost 1.89.0, pr ref: https://github.com/alanxz/SimpleAmqpClient/pull/356
    patch do
      url "https://github.com/alanxz/SimpleAmqpClient/commit/3d3c669608b0dc3ae54e9caae6244bdcc38ca054.patch?full_index=1"
      sha256 "652aad326ace036498e2f990f6fecaa9d2472e04885f581d773fb1fbf3809e9c"
      type :backport
      resolves "https://github.com/alanxz/SimpleAmqpClient/pull/356"
    end
  end

  bottle do
    manifest_sha256 "d07574039ba7ce196404c3874571ba48f0f980e003291b1dd9941a98d63fb806"
    sha256 cellar: :any, arm64_golden_gate: "ba5fbad2b234fb79af6fb7cfdd404ab9051e3aeafdc0dbfe9393e2a39a0ef4b1"
    sha256 cellar: :any, arm64_tahoe:       "7889223fc47927532a9d9fd23aee2fb7178124476f2adea7966ae4a1fb29c95f"
    sha256 cellar: :any, arm64_sequoia:     "c28d693cb957ad34d0e80c0768d778a64e778c3addc5705b76323f89cd668984"
    sha256 cellar: :any, arm64_linux:       "44ef410873e74a3ef6d47fa89bd938c55a577e07b3d790e263dfa580f754dee1"
    sha256 cellar: :any, x86_64_linux:      "a0aa1b6533922d4a7ed594155f6f7798c1119eae9f9cf6a9453405b6e21133f6"
  end

  depends_on "cmake" => :build
  depends_on "boost"
  depends_on "rabbitmq-c"

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", "-DBUILD_API_DOCS=OFF", "-DCMAKE_CXX_STANDARD=14", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <SimpleAmqpClient/SimpleAmqpClient.h>
      #include <string>
      int main() {
        const std::string expected = "test body";
        AmqpClient::BasicMessage::ptr_t msg = AmqpClient::BasicMessage::Create(expected);

        if(msg->Body() != expected) return 1;

        return 0;
      }
    CPP
    system ENV.cxx, "test.cpp", "-std=c++14", "-L#{lib}", "-lSimpleAmqpClient", "-o", "test"
    system "./test"
  end
end
