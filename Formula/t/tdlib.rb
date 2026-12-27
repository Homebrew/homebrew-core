class Tdlib < Formula
  desc "Cross-platform library for building Telegram clients"
  homepage "https://core.telegram.org/tdlib"
  url "https://github.com/tdlib/td/archive/refs/tags/v1.8.72.tar.gz"
  sha256 "a985e5dff9303878abcac9262beedcdc3061e5c03bcdcc452f5545b97ab29eab"
  license "BSL-1.0"
  head "https://github.com/tdlib/td.git", branch: "master"

  bottle do
    manifest_sha256 "ff6f8a4d175848f82db283e88cfd67aac0b667c97af11aec9b9ac6cf766d62e3"
    sha256 cellar: :any, arm64_golden_gate: "b7d4c95eda0dd4e7ea81095ce0e47adaa47fdf2b02f411284c5eb93c89bbe2bf"
    sha256 cellar: :any, arm64_tahoe:       "144bd7138d31f20f870abf121fe5de1c1aa2b96162b7df4a5a4334f172203c1f"
    sha256 cellar: :any, arm64_sequoia:     "de05625843d170827f4396643c23ca8c36de3ff34fa12826cfb6d738a05150b7"
    sha256 cellar: :any, arm64_linux:       "eb54019716aef541aae554830ccd03456f05c5c4b8bbadfdaddd2ba95cb38912"
    sha256 cellar: :any, x86_64_linux:      "1ea3ce848f46921fa6859010c8f9f7044eb21e47a7caba45c6722884bee02f39"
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
