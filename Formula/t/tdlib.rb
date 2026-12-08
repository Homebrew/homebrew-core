class Tdlib < Formula
  desc "Cross-platform library for building Telegram clients"
  homepage "https://core.telegram.org/tdlib"
  url "https://github.com/tdlib/td/archive/refs/tags/v1.8.71.tar.gz"
  sha256 "ca92c4f7f984ca2105c7870d13cee5855a3f935a3d46c081ed9fd8a417d1c1ae"
  license "BSL-1.0"
  head "https://github.com/tdlib/td.git", branch: "master"

  bottle do
    manifest_sha256 "d5d1b43ef9c9654353dea543e5344c51a822f8bcabdecbb2494438b040b0f3ee"
    sha256 cellar: :any, arm64_golden_gate: "33a544e4c26142cedbd0f45bc8060c229606b73dcf28790261e8f7de24c9ae67"
    sha256 cellar: :any, arm64_tahoe:       "faceeb30e5646985fd257606d4e473853c080da6a0ebe8fffe80f591ef2de07f"
    sha256 cellar: :any, arm64_sequoia:     "3547c483a74c9832df62765a8c4c7cbfdbb2659f8376cf276fb572bbd7db7dd3"
    sha256 cellar: :any, arm64_linux:       "e18bc64b5887cb2d0d918b8ecb2f6494d6cb50d34e0c573e01d533dd46a71f8b"
    sha256 cellar: :any, x86_64_linux:      "c1fc6657a2845498175a38c1e9fcce1dec49e94db3b98c7100712ec8ea8843c2"
  end

  depends_on "cmake" => :build
  depends_on "gperf" => :build
  depends_on "openssl@4"
  depends_on "readline"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    # Workaround to build with CMake 4
    args = %w[-DCMAKE_POLICY_VERSION_MINIMUM=3.5]
    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"tdjson_example.cpp").write <<~CPP
      #include "td/telegram/td_json_client.h"
      #include <iostream>

      int main() {
        void* client = td_json_client_create();
        if (!client) return 1;
        std::cout << "Client created: " << client;
        return 0;
      }
    CPP

    system ENV.cxx, "tdjson_example.cpp", "-L#{lib}", "-ltdjson", "-o", "tdjson_example"
    assert_match "Client created", shell_output("./tdjson_example")
  end
end
